# Lab, stage 0 of docs/dominio-oci-gerado-pelo-cross-cloud-plano.md (CloudMan repository).
#
# An AWS state that writes the OCI identity domain of a Cross-Cloud component with a second
# provider (oci), as the component would in its own state (K). The function's state (C) is
# stateLabDomainC, in the tenancy folder, which writes the applications into this domain.
#
# Measures:
#   1. the domain, its settings and its destroy-time deactivation applied from an AWS state;
#   2. the OIDC provider and the role of the component citing the domain in the same state;
#   3. option a of section 5: the deactivation first deactivates and deletes the applications
#      the component's caller created in the domain, so this state can be destroyed before C;
#   4. the identity limits of the tenancy.

locals {
  tenancy     = "ocid1.tenancy.oc1..aaaaaaaatilrhjgqme27nbrw5y2cnieomvuheg2oqnlvoakkjvw2afaqjzca"
  domain_name = "struct8-k-lab"
  caller_base = "lab-k-caller"
  audience    = "sts.amazonaws.com/lab-k-caller"
}

### OCI: the identity domain ###

data "oci_identity_domains_setting" "lab_settings" {
  setting_id    = "Settings"
  idcs_endpoint = oci_identity_domain.lab.url
}

resource "oci_identity_domain" "lab" {
  compartment_id     = local.tenancy
  display_name       = local.domain_name
  description        = "Lab: identity domain written by an AWS state"
  home_region        = "sa-saopaulo-1"
  is_hidden_on_login = true
  license_type       = "free"
  freeform_tags = {
    Name = local.domain_name
    Lab  = "stage-0"
  }
}

resource "oci_identity_domains_setting" "lab" {
  setting_id                 = "Settings"
  csr_access                 = coalesce(data.oci_identity_domains_setting.lab_settings.csr_access, "none")
  idcs_endpoint              = oci_identity_domain.lab.url
  issuer                     = trimsuffix(oci_identity_domain.lab.url, ":443")
  schemas                    = ["urn:ietf:params:scim:schemas:oracle:idcs:Settings"]
  signing_cert_public_access = true
  depends_on                 = [terraform_data.lab_deactivate]
}

# Deactivates the identity domain before it is destroyed. Option a: first deactivates and
# deletes the applications whose name starts with the caller's base, which another state
# writes, so OCI accepts the deactivation without waiting for that state's destroy.
resource "terraform_data" "lab_deactivate" {
  triggers_replace = "https://identity.sa-saopaulo-1.oci.oraclecloud.com/20160918/domains/${oci_identity_domain.lab.id}"
  input = {
    idcs   = oci_identity_domain.lab.url
    prefix = local.caller_base
  }
  provisioner "local-exec" {
    command     = <<EOF
set -e
DOMAIN_URL="${self.triggers_replace}"
IDCS="${self.input.idcs}"
PREFIX="${self.input.prefix}"
OUT="$(mktemp)"; HEAD="$(mktemp)"; CLEAN="$OUT $HEAD"
trap 'rm -f $CLEAN' EXIT
if [ -z "$OCI_RESOURCE_PRINCIPAL_RPST" ]; then
  echo "No OCI credentials reach the machine that runs the destroy." >&2
  exit 1
fi
if [ -f "$OCI_RESOURCE_PRINCIPAL_RPST" ]; then RPST="$(cat "$OCI_RESOURCE_PRINCIPAL_RPST")"; else RPST="$OCI_RESOURCE_PRINCIPAL_RPST"; fi
PEM="$OCI_RESOURCE_PRINCIPAL_PRIVATE_PEM"
if [ ! -f "$PEM" ]; then PEM="$(mktemp)"; CLEAN="$CLEAN $PEM"; printf '%s\n' "$OCI_RESOURCE_PRINCIPAL_PRIVATE_PEM" > "$PEM"; fi
# send METHOD URL BODY: sets STATUS to the HTTP status and OUT to the response body.
send() {
  HOST="$(printf '%s' "$2" | sed -e 's|^https://||' -e 's|/.*||' -e 's|:443$||')"
  TARGET="/$(printf '%s' "$2" | sed -e 's|^https://[^/]*/||')"
  VERB="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
  NOW="$(LC_ALL=C date -u '+%a, %d %b %Y %H:%M:%S GMT')"
  if [ "$1" = GET ] || [ "$1" = DELETE ]; then
    SIGNATURE="$(printf 'date: %s\n(request-target): %s %s\nhost: %s' "$NOW" "$VERB" "$TARGET" "$HOST" | openssl dgst -sha256 -sign "$PEM" | openssl base64 -A)"
    curl -sS -X "$1" -D "$HEAD" -o "$OUT" -H "date: $NOW" -H 'authorization: Signature version="1",keyId="ST$'"$RPST"'",algorithm="rsa-sha256",headers="date (request-target) host",signature="'"$SIGNATURE"'"' "$2"
  else
    SHA="$(printf '%s' "$3" | openssl dgst -sha256 -binary | openssl base64 -A)"
    LEN="$(printf '%s' "$3" | wc -c | tr -d ' ')"
    SIGNATURE="$(printf 'date: %s\n(request-target): %s %s\nhost: %s\nx-content-sha256: %s\ncontent-type: application/json\ncontent-length: %s' "$NOW" "$VERB" "$TARGET" "$HOST" "$SHA" "$LEN" | openssl dgst -sha256 -sign "$PEM" | openssl base64 -A)"
    curl -sS -X "$1" -D "$HEAD" -o "$OUT" -H "date: $NOW" -H "x-content-sha256: $SHA" -H "content-type: application/json" -H "content-length: $LEN" -H 'authorization: Signature version="1",keyId="ST$'"$RPST"'",algorithm="rsa-sha256",headers="date (request-target) host x-content-sha256 content-type content-length",signature="'"$SIGNATURE"'"' --data-binary "$3" "$2"
  fi
  STATUS="$(sed -n '1s/^HTTP[^ ]* \([0-9][0-9][0-9]\).*/\1/p' "$HEAD")"
}

# 1. The caller's applications.
send GET "$IDCS/admin/v1/Apps?filter=displayName%20sw%20%22$PREFIX%22&attributes=displayName,active&count=100" ''
case "$STATUS" in
  200) ;;
  404) echo "Identity domain no longer answers."; APPS="" ;;
  *) cat "$OUT" >&2; echo "Could not list the applications (HTTP $STATUS)." >&2; exit 1 ;;
esac
if [ "$STATUS" = 200 ]; then
  APPS="$(python3 -c 'import json,sys; [print(r["id"] + " " + r.get("displayName", "")) for r in json.load(open(sys.argv[1])).get("Resources", [])]' "$OUT")"
fi
COUNT=0
while read -r APP_ID APP_NAME; do
  [ -n "$APP_ID" ] || continue
  send PUT "$IDCS/admin/v1/AppStatusChanger/$APP_ID" '{"active":false,"schemas":["urn:ietf:params:scim:schemas:oracle:idcs:AppStatusChanger"]}'
  echo "Deactivate $APP_NAME: HTTP $STATUS"
  case "$STATUS" in 200|204|404) ;; *) cat "$OUT" >&2; exit 1 ;; esac
  send DELETE "$IDCS/admin/v1/Apps/$APP_ID?forceDelete=true" ''
  echo "Delete $APP_NAME: HTTP $STATUS"
  case "$STATUS" in 200|204|404) ;; *) cat "$OUT" >&2; exit 1 ;; esac
  COUNT=$((COUNT + 1))
done <<APPS_LIST
$APPS
APPS_LIST
echo "Applications removed before the domain: $COUNT"

# 2. The domain, as the generator does today (handlers/identityDomain.ts).
REFUSED="$(mktemp)"; CLEAN="$CLEAN $REFUSED"
send POST "$DOMAIN_URL/actions/deactivate" ''
ACCEPTED="$STATUS"
case "$ACCEPTED" in
  200|202|204) echo "Deactivating the identity domain." ;;
  404) echo "Identity domain no longer exists."; exit 0 ;;
  *) cp "$OUT" "$REFUSED" ;;
esac
TRIES=0
while :; do
  send GET "$DOMAIN_URL" ''
  STATE="$(sed -n 's/.*"lifecycleState" *: *"\([A-Z_]*\)".*/\1/p' "$OUT" | head -n 1)"
  case "$STATUS/$STATE" in
    404/*) echo "Identity domain no longer exists."; exit 0 ;;
    200/INACTIVE) echo "Identity domain deactivated after $TRIES checks."; exit 0 ;;
    200/*) ;;
    *) cat "$OUT" >&2; echo "The state of the identity domain could not be read (HTTP $STATUS)." >&2; exit 1 ;;
  esac
  case "$ACCEPTED" in
    200|202|204) ;;
    *) cat "$REFUSED" >&2; echo "The identity domain refused the deactivation (HTTP $ACCEPTED)." >&2; exit 1 ;;
  esac
  TRIES=$((TRIES + 1))
  if [ "$TRIES" -ge 120 ]; then echo "The identity domain did not read INACTIVE within 20 minutes." >&2; exit 1; fi
  sleep 10
done
    EOF
    interpreter = ["/bin/bash", "-c"]
    when        = destroy
  }
}

### AWS: the trust of the component ###

resource "aws_iam_openid_connect_provider" "lab" {
  url             = trimsuffix(oci_identity_domain.lab.url, ":443")
  client_id_list  = [local.audience]
  thumbprint_list = ["0000000000000000000000000000000000000000"]
  depends_on      = [oci_identity_domains_setting.lab]
}

data "aws_iam_policy_document" "lab_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.lab.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${replace(aws_iam_openid_connect_provider.lab.url, "https://", "")}:aud"
      values   = [local.audience]
    }
  }
}

# No permission is attached: the lab only assumes the role.
resource "aws_iam_role" "lab" {
  name               = "struct8-k-lab-caller"
  description        = "Lab: assumed by a token of the identity domain struct8-k-lab"
  assume_role_policy = data.aws_iam_policy_document.lab_trust.json
}

### Identity limits of the tenancy ###

data "oci_limits_services" "all" {
  compartment_id = local.tenancy
}

locals {
  identity_services = [for s in data.oci_limits_services.all.services : s.name if length(regexall("ident", lower(s.name))) > 0]
}

data "oci_limits_limit_values" "identity" {
  for_each       = toset(local.identity_services)
  compartment_id = local.tenancy
  service_name   = each.value
}

locals {
  domain_limits = flatten([
    for svc, v in data.oci_limits_limit_values.identity : [
      for l in v.limit_values : { svc = svc, name = l.name } if length(regexall("domain", lower(l.name))) > 0 && l.scope_type != "AD"
    ]
  ])
}

data "oci_limits_resource_availability" "domains" {
  for_each       = { for d in local.domain_limits : "${d.svc}/${d.name}" => d }
  compartment_id = local.tenancy
  service_name   = each.value.svc
  limit_name     = each.value.name
}

# The availability API answers null for the global domain limits, so the domains in use are
# counted from the domains of every compartment of the tenancy.
data "oci_identity_compartments" "all" {
  compartment_id            = local.tenancy
  compartment_id_in_subtree = true
  access_level              = "ANY"
  state                     = "ACTIVE"
}

data "oci_identity_domains" "existing" {
  for_each       = toset(concat([local.tenancy], [for c in data.oci_identity_compartments.all.compartments : c.id]))
  compartment_id = each.value
}

locals {
  existing_domains = flatten([
    for cid, v in data.oci_identity_domains.existing : [
      for d in v.domains : "${d.display_name} license=${coalesce(d.license_type, "?")} state=${coalesce(d.state, "?")} type=${coalesce(d.type, "?")}"
    ]
  ])
}

output "domain_url" {
  value = oci_identity_domain.lab.url
}

output "role_arn" {
  value = aws_iam_role.lab.arn
}

output "identity_limit_services" {
  value = local.identity_services
}

output "identity_limits" {
  value = { for k, v in data.oci_limits_limit_values.identity : k => [for l in v.limit_values : "${l.name}=${l.value} (${l.scope_type})"] }
}

output "domain_limit_availability" {
  value = { for k, v in data.oci_limits_resource_availability.domains : k => { used = v.used, available = v.available } }
}

output "existing_domains" {
  value = local.existing_domains
}
