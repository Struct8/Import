enabled = true

region = "us-east-2"

namespace = "eg"

stage = "test"

name = "day-search"

availability_zones = ["us-east-2a", "us-east-2b"]

instance_type = "m6g.large.elasticsearch"

elasticsearch_version = "7.10"

instance_count = 4

zone_awareness_enabled = true

encrypt_at_rest_enabled = true

dedicated_master_enabled = true

elasticsearch_subdomain_name = ""

kibana_subdomain_name = ""

ebs_volume_size = 20

create_iam_service_linked_role = false

dns_zone_id = ""

kibana_hostname_enabled = false

domain_hostname_enabled = false
