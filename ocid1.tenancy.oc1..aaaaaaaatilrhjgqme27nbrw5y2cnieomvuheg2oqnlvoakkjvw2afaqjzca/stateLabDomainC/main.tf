# Lab, stage 0 of docs/dominio-oci-gerado-pelo-cross-cloud-plano.md (CloudMan repository).
#
# The function's state (C) of a Cross-Cloud component whose identity domain is written by the
# component's AWS state (K, 952133486861/stateLabDomainK). This state writes what the generator
# writes today in the function's state (handlers/workloadIdentityAwsCaller.ts): the client
# certificate, the resource application, the client application and their destroy-time
# deactivations, reading the domain by name. The certificate is of a key made here instead of
# the Vault key, because the lab measures the order between the states, not the signature.
#
# Measures:
#   1. this state applied after K, with the domain read by its name;
#   2. a token of the domain accepted by the role of K (terraform_data.token_check, in the log);
#   3. the destroy of this state after K removed the applications and the domain.

# Every domain of the tenancy root. When the domain of K no longer exists (K was destroyed
# first), the endpoint falls back to the Default domain, so the configuration stays valid and
# the destroy of this state can run; the applications were already removed by K.
data "oci_identity_domains" "lab" {
  compartment_id = "ocid1.tenancy.oc1..aaaaaaaatilrhjgqme27nbrw5y2cnieomvuheg2oqnlvoakkjvw2afaqjzca"
}

locals {
  lab_domain_url     = one([for it in data.oci_identity_domains.lab.domains : it.url if it.display_name == "struct8-k-lab" && it.state == "ACTIVE"])
  default_domain_url = one([for it in data.oci_identity_domains.lab.domains : it.url if it.type == "DEFAULT"])
  domain_url         = coalesce(local.lab_domain_url, local.default_domain_url)
}

resource "tls_private_key" "client" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_self_signed_cert" "client" {
  private_key_pem       = tls_private_key.client.private_key_pem
  validity_period_hours = 720
  allowed_uses          = ["digital_signature"]
  subject {
    common_name = "lab-k-caller-client"
  }
}

resource "oci_identity_domains_app" "caller_sts" {
  display_name      = "lab-k-caller-sts"
  active            = true
  audience          = "sts.amazonaws.com/lab-k-caller"
  description       = "Lab: application written by the function state in a domain of an AWS state."
  force_delete      = true
  idcs_endpoint     = local.domain_url
  is_oauth_resource = true
  schemas           = ["urn:ietf:params:scim:schemas:oracle:idcs:App"]
  based_on_template {
    value = "CustomWebAppTemplateId"
  }
  lifecycle {
    ignore_changes = [schemas]
  }
  scopes {
    value = "/"
  }
}

resource "oci_identity_domains_app" "caller" {
  display_name    = "lab-k-caller"
  active          = true
  allowed_grants  = ["client_credentials"]
  client_type     = "trusted"
  description     = "Lab: application written by the function state in a domain of an AWS state."
  force_delete    = true
  idcs_endpoint   = local.domain_url
  is_oauth_client = true
  schemas         = ["urn:ietf:params:scim:schemas:oracle:idcs:App"]
  allowed_scopes {
    fqs = "${oci_identity_domains_app.caller_sts.audience}/"
  }
  based_on_template {
    value = "CustomWebAppTemplateId"
  }
  certificates {
    cert_alias = oci_identity_domains_oauth_client_certificate.caller.certificate_alias
  }
  lifecycle {
    ignore_changes = [schemas]
  }
}

resource "oci_identity_domains_oauth_client_certificate" "caller" {
  certificate_alias     = "lab-k-caller-client"
  idcs_endpoint         = local.domain_url
  schemas               = ["urn:ietf:params:scim:schemas:oracle:idcs:OAuthClientCertificate"]
  x509base64certificate = replace(replace(replace(tls_self_signed_cert.client.cert_pem, "-----BEGIN CERTIFICATE-----", ""), "-----END CERTIFICATE-----", ""), "\n", "")
}

# Deactivates the identity domain application lab-k-caller when it is destroyed or replaced.
# The identity domain does not delete an active application.
# It also removes the certificates of the application, which the identity domain would delete with it.
resource "terraform_data" "caller_deactivate" {
  triggers_replace = "${local.domain_url}/admin/v1/AppStatusChanger/${oci_identity_domains_app.caller.id}"
  provisioner "local-exec" {
    command = <<EOF
set -e
APP_STATUS_URL="${self.triggers_replace}"
HOST="$(printf '%s' "$APP_STATUS_URL" | sed -e 's|^https://||' -e 's|/.*||' -e 's|:443$||')"
OUT="$(mktemp)"; HEAD="$(mktemp)"; CLEAN="$OUT $HEAD"
trap 'rm -f $CLEAN' EXIT
if [ -n "$OCI_RESOURCE_PRINCIPAL_RPST" ]; then
  MODE=sign
  if [ -f "$OCI_RESOURCE_PRINCIPAL_RPST" ]; then RPST="$(cat "$OCI_RESOURCE_PRINCIPAL_RPST")"; else RPST="$OCI_RESOURCE_PRINCIPAL_RPST"; fi
  PEM="$OCI_RESOURCE_PRINCIPAL_PRIVATE_PEM"
  if [ ! -f "$PEM" ]; then PEM="$(mktemp)"; CLEAN="$CLEAN $PEM"; printf '%s\n' "$OCI_RESOURCE_PRINCIPAL_PRIVATE_PEM" > "$PEM"; fi
elif command -v oci > /dev/null 2>&1; then
  MODE=cli
else
  echo "No OCI credentials reach the machine that runs the destroy, and they deactivate the application lab-k-caller before it is deleted." >&2
  exit 1
fi
# send METHOD URL BODY: sets STATUS to the HTTP status and OUT to the response body.
send() {
  TARGET="/$(printf '%s' "$2" | sed -e 's|^https://[^/]*/||')"
  if [ "$MODE" = sign ]; then
    VERB="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
    NOW="$(LC_ALL=C date -u '+%a, %d %b %Y %H:%M:%S GMT')"
    SHA="$(printf '%s' "$3" | openssl dgst -sha256 -binary | openssl base64 -A)"
    LEN="$(printf '%s' "$3" | wc -c | tr -d ' ')"
    SIGNATURE="$(printf 'date: %s\n(request-target): %s %s\nhost: %s\nx-content-sha256: %s\ncontent-type: application/json\ncontent-length: %s' "$NOW" "$VERB" "$TARGET" "$HOST" "$SHA" "$LEN" | openssl dgst -sha256 -sign "$PEM" | openssl base64 -A)"
    curl -sS -X "$1" -D "$HEAD" -o "$OUT" -H "date: $NOW" -H "x-content-sha256: $SHA" -H "content-type: application/json" -H "content-length: $LEN" -H 'authorization: Signature version="1",keyId="ST$'"$RPST"'",algorithm="rsa-sha256",headers="date (request-target) host x-content-sha256 content-type content-length",signature="'"$SIGNATURE"'"' --data-binary "$3" "$2"
    STATUS="$(sed -n '1s/^HTTP[^ ]* \([0-9][0-9][0-9]\).*/\1/p' "$HEAD")"
  else
    oci raw-request --http-method "$1" --target-uri "$2" --request-body "$3" > "$OUT" 2>&1 || true
    STATUS="$(sed -n 's/.*"status": *"\([0-9][0-9][0-9]\).*/\1/p' "$OUT" | head -n 1)"
  fi
  }
send PUT "$APP_STATUS_URL" '{"active":false,"schemas":["urn:ietf:params:scim:schemas:oracle:idcs:AppStatusChanger"]}'
case "$STATUS" in
  200|204) echo "Application lab-k-caller deactivated." ;;
  404) echo "Application lab-k-caller no longer exists."; exit 0 ;;
  403) if grep -qi '<html' "$OUT"; then echo "Identity domain no longer serves the application lab-k-caller (HTML 403 page)."; exit 0; fi; cat "$OUT" >&2; echo "The identity domain refused the deactivation of lab-k-caller (HTTP 403)." >&2; exit 1 ;;
  *) cat "$OUT" >&2; echo "The identity domain did not deactivate the application lab-k-caller (HTTP $STATUS)." >&2; exit 1 ;;
esac
send PATCH "$(printf '%s' "$APP_STATUS_URL" | sed -e 's|/AppStatusChanger/|/Apps/|')" '{"schemas":["urn:ietf:params:scim:api:messages:2.0:PatchOp"],"Operations":[{"op":"remove","path":"certificates"}]}'
case "$STATUS" in
  200|204) echo "Certificates removed from the application lab-k-caller." ;;
  404) echo "Application lab-k-caller no longer exists." ;;
  *) cat "$OUT" >&2; echo "The identity domain did not remove the certificates from the application lab-k-caller (HTTP $STATUS)." >&2; exit 1 ;;
esac
    EOF
    interpreter = ["/bin/bash", "-c"]
    when        = destroy
  }
}

# Deactivates the identity domain application lab-k-caller-sts when it is destroyed or replaced.
# The identity domain does not delete an active application.
resource "terraform_data" "caller_sts_deactivate" {
  triggers_replace = "${local.domain_url}/admin/v1/AppStatusChanger/${oci_identity_domains_app.caller_sts.id}"
  provisioner "local-exec" {
    command = <<EOF
set -e
APP_STATUS_URL="${self.triggers_replace}"
HOST="$(printf '%s' "$APP_STATUS_URL" | sed -e 's|^https://||' -e 's|/.*||' -e 's|:443$||')"
OUT="$(mktemp)"; HEAD="$(mktemp)"; CLEAN="$OUT $HEAD"
trap 'rm -f $CLEAN' EXIT
if [ -n "$OCI_RESOURCE_PRINCIPAL_RPST" ]; then
  MODE=sign
  if [ -f "$OCI_RESOURCE_PRINCIPAL_RPST" ]; then RPST="$(cat "$OCI_RESOURCE_PRINCIPAL_RPST")"; else RPST="$OCI_RESOURCE_PRINCIPAL_RPST"; fi
  PEM="$OCI_RESOURCE_PRINCIPAL_PRIVATE_PEM"
  if [ ! -f "$PEM" ]; then PEM="$(mktemp)"; CLEAN="$CLEAN $PEM"; printf '%s\n' "$OCI_RESOURCE_PRINCIPAL_PRIVATE_PEM" > "$PEM"; fi
elif command -v oci > /dev/null 2>&1; then
  MODE=cli
else
  echo "No OCI credentials reach the machine that runs the destroy, and they deactivate the application lab-k-caller-sts before it is deleted." >&2
  exit 1
fi
# send METHOD URL BODY: sets STATUS to the HTTP status and OUT to the response body.
send() {
  TARGET="/$(printf '%s' "$2" | sed -e 's|^https://[^/]*/||')"
  if [ "$MODE" = sign ]; then
    VERB="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
    NOW="$(LC_ALL=C date -u '+%a, %d %b %Y %H:%M:%S GMT')"
    SHA="$(printf '%s' "$3" | openssl dgst -sha256 -binary | openssl base64 -A)"
    LEN="$(printf '%s' "$3" | wc -c | tr -d ' ')"
    SIGNATURE="$(printf 'date: %s\n(request-target): %s %s\nhost: %s\nx-content-sha256: %s\ncontent-type: application/json\ncontent-length: %s' "$NOW" "$VERB" "$TARGET" "$HOST" "$SHA" "$LEN" | openssl dgst -sha256 -sign "$PEM" | openssl base64 -A)"
    curl -sS -X "$1" -D "$HEAD" -o "$OUT" -H "date: $NOW" -H "x-content-sha256: $SHA" -H "content-type: application/json" -H "content-length: $LEN" -H 'authorization: Signature version="1",keyId="ST$'"$RPST"'",algorithm="rsa-sha256",headers="date (request-target) host x-content-sha256 content-type content-length",signature="'"$SIGNATURE"'"' --data-binary "$3" "$2"
    STATUS="$(sed -n '1s/^HTTP[^ ]* \([0-9][0-9][0-9]\).*/\1/p' "$HEAD")"
  else
    oci raw-request --http-method "$1" --target-uri "$2" --request-body "$3" > "$OUT" 2>&1 || true
    STATUS="$(sed -n 's/.*"status": *"\([0-9][0-9][0-9]\).*/\1/p' "$OUT" | head -n 1)"
  fi
  }
send PUT "$APP_STATUS_URL" '{"active":false,"schemas":["urn:ietf:params:scim:schemas:oracle:idcs:AppStatusChanger"]}'
case "$STATUS" in
  200|204) echo "Application lab-k-caller-sts deactivated." ;;
  404) echo "Application lab-k-caller-sts no longer exists."; exit 0 ;;
  403) if grep -qi '<html' "$OUT"; then echo "Identity domain no longer serves the application lab-k-caller-sts (HTML 403 page)."; exit 0; fi; cat "$OUT" >&2; echo "The identity domain refused the deactivation of lab-k-caller-sts (HTTP 403)." >&2; exit 1 ;;
  *) cat "$OUT" >&2; echo "The identity domain did not deactivate the application lab-k-caller-sts (HTTP $STATUS)." >&2; exit 1 ;;
esac
    EOF
    interpreter = ["/bin/bash", "-c"]
    when        = destroy
  }
}

# A token of the domain for the component's audience, then AssumeRoleWithWebIdentity on the
# role of K. Prints only HTTP statuses, the token's claims and the assumed role, and never fails
# the apply: it is a reading.
resource "terraform_data" "token_check" {
  triggers_replace = oci_identity_domains_app.caller.name
  depends_on       = [terraform_data.caller_deactivate, terraform_data.caller_sts_deactivate]
  provisioner "local-exec" {
    environment = {
      DOMAIN    = local.domain_url
      CLIENT_ID = oci_identity_domains_app.caller.name
      AUDIENCE  = oci_identity_domains_app.caller_sts.audience
      CERT_PEM  = tls_self_signed_cert.client.cert_pem
      KEY_PEM   = nonsensitive(tls_private_key.client.private_key_pem)
      ROLE_ARN  = "arn:aws:iam::952133486861:role/struct8-k-lab-caller"
    }
    interpreter = ["python3", "-c"]
    command     = <<EOF
import base64, json, os, re, ssl, subprocess, tempfile, time, uuid, urllib.parse, urllib.request, urllib.error, hashlib

def b64u(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()

def post(url, form, accept):
    request = urllib.request.Request(url, data=urllib.parse.urlencode(form).encode(), method="POST",
        headers={"content-type": "application/x-www-form-urlencoded", "accept": accept})
    try:
        with urllib.request.urlopen(request, timeout=30) as answer:
            return answer.status, answer.read()
    except urllib.error.HTTPError as error:
        return error.code, error.read()
    except Exception as error:
        return 0, type(error).__name__.encode()

try:
    domain = os.environ["DOMAIN"]
    if domain.endswith(":443"):
        domain = domain[:-4]
    client = os.environ["CLIENT_ID"]
    der = ssl.PEM_cert_to_DER_cert(os.environ["CERT_PEM"])
    x5t = b64u(hashlib.sha1(der).digest())
    now = int(time.time())
    header = b64u(json.dumps({"alg": "RS256", "typ": "JWT", "x5t": x5t}).encode())
    claims = {"iss": client, "sub": client, "aud": ["https://identity.oraclecloud.com/", domain],
              "iat": now, "nbf": now - 30, "exp": now + 300, "jti": str(uuid.uuid4())}
    payload = b64u(json.dumps(claims).encode())
    with tempfile.NamedTemporaryFile("w", delete=False) as key:
        key.write(os.environ["KEY_PEM"])
    os.chmod(key.name, 0o600)
    signature = subprocess.run(["openssl", "dgst", "-sha256", "-sign", key.name],
        input=(header + "." + payload).encode(), capture_output=True, check=True).stdout
    os.unlink(key.name)
    assertion = header + "." + payload + "." + b64u(signature)
    status, raw = post(domain + "/oauth2/v1/token", {
        "grant_type": "client_credentials", "scope": os.environ["AUDIENCE"] + "/",
        "client_assertion_type": "urn:ietf:params:oauth:client-assertion-type:jwt-bearer",
        "client_assertion": assertion, "client_id": client}, "application/json")
    try:
        body = json.loads(raw or b"{}")
    except ValueError:
        body = {}
    token = body.get("access_token") if isinstance(body, dict) else None
    print("LAB domain token: HTTP", status, "error:", body.get("error") if isinstance(body, dict) else None)
    if token:
        part = token.split(".")[1]
        seen = json.loads(base64.urlsafe_b64decode(part + "=" * (-len(part) % 4)))
        print("LAB token claims: iss=" + str(seen.get("iss")) + " aud=" + str(seen.get("aud")) + " sub=" + str(seen.get("sub")))
        status, raw = post("https://sts.us-east-1.amazonaws.com/", {
            "Action": "AssumeRoleWithWebIdentity", "Version": "2011-06-15",
            "RoleArn": os.environ["ROLE_ARN"], "RoleSessionName": "struct8-k-lab",
            "WebIdentityToken": token, "DurationSeconds": "900"}, "application/xml")
        text = raw.decode(errors="replace")
        arn = re.search(r"<Arn>([^<]*)</Arn>", text)
        code = re.search(r"<Code>([^<]*)</Code>", text)
        message = re.search(r"<Message>([^<]*)</Message>", text)
        print("LAB sts: HTTP", status, "assumed:", arn.group(1) if arn else None,
              "error:", code.group(1) if code else None, message.group(1) if message else None)
except Exception as error:
    print("LAB token check stopped:", type(error).__name__, str(error)[:200])
EOF
  }
}
