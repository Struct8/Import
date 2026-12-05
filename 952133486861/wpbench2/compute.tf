resource "aws_launch_template" "wpbench2-lt" {
  image_id               = "resolve:ssm:/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
  name                   = "wpbench2-lt"
  instance_type          = "t3.medium"
  update_default_version = true
  user_data = base64encode(<<-EOFUData
#!/bin/bash

# --- BEGIN STRUCT8 VARIABLES ---
cat << 'EOFENV' > /etc/struct8_env
NAME="wpbench2-asg"
REGION="${data.aws_region.current.region}"
ACCOUNT="${data.aws_caller_identity.current.account_id}"
AWS_DB_INSTANCE_NAME_0="${aws_db_instance.wpbench2-db.identifier}"
AWS_DB_INSTANCE_ENGINE_0="${aws_db_instance.wpbench2-db.engine}"
AWS_DB_INSTANCE_ENDPOINT_0="${aws_db_instance.wpbench2-db.endpoint}"
AWS_DB_INSTANCE_DB_NAME_0="${aws_db_instance.wpbench2-db.db_name}"
AWS_DB_INSTANCE_SECRET_ARN_0="${one(aws_db_instance.wpbench2-db.master_user_secret[*].secret_arn)}"
AWS_DB_INSTANCE_USER_NAME_0="${one(aws_db_instance.wpbench2-db.master_user_secret[*].secret_arn)}:username::"
AWS_EFS_FILE_SYSTEM_ID_0="${aws_efs_file_system.wpbench2-efs.id}"
EOFENV
cat /etc/struct8_env >> /etc/environment
sed 's/^/export /' /etc/struct8_env > /etc/profile.d/struct8_vars.sh
chmod +x /etc/profile.d/struct8_vars.sh
chmod 644 /etc/struct8_env
# --- END STRUCT8 VARIABLES ---

# --- BEGIN STRUCT8 EFS ---
command -v mount.efs >/dev/null 2>&1 || yum install -y amazon-efs-utils >/dev/null 2>&1 || dnf install -y amazon-efs-utils >/dev/null 2>&1 || apt-get install -y amazon-efs-utils >/dev/null 2>&1 || true
mkdir -p /mnt/efs
mount -t efs -o tls,accesspoint=${aws_efs_access_point.ap_wpbench2-asg_wpbench2-efs.id} ${aws_efs_access_point.ap_wpbench2-asg_wpbench2-efs.file_system_id}:/ /mnt/efs
grep -q " /mnt/efs efs " /etc/fstab || echo "${aws_efs_access_point.ap_wpbench2-asg_wpbench2-efs.file_system_id}:/ /mnt/efs efs _netdev,tls,accesspoint=${aws_efs_access_point.ap_wpbench2-asg_wpbench2-efs.id} 0 0" >> /etc/fstab
# --- END STRUCT8 EFS ---

# --- WordPress bootstrap (wpbench2) ---
set -ux
source /etc/struct8_env

# Apache, PHP and tools
dnf install -y httpd php php-fpm php-mysqli php-json php-gd php-mbstring php-xml jq wget tar

# WordPress code
cd /tmp
wget -q https://wordpress.org/latest.tar.gz
tar -xzf latest.tar.gz
mkdir -p /var/www/html/wp-content

# EFS (mounted by Struct8 at /mnt/efs through the access point) -> /var/www/html/wp-content
mountpoint -q /var/www/html/wp-content || mount --bind /mnt/efs /var/www/html/wp-content
grep -q " /var/www/html/wp-content " /etc/fstab || echo "/mnt/efs /var/www/html/wp-content none bind,_netdev 0 0" >> /etc/fstab
cp -an /tmp/wordpress/wp-content/. /var/www/html/wp-content/ || true
find /tmp/wordpress -mindepth 1 -maxdepth 1 ! -name wp-content -exec cp -a {} /var/www/html/ \;

# Database credentials: master user secret kept by RDS in Secrets Manager
SECRET_JSON=$(aws secretsmanager get-secret-value --region "$REGION" --secret-id "$AWS_DB_INSTANCE_SECRET_ARN_0" --query SecretString --output text)
export WP_DB_USER=$(echo "$SECRET_JSON" | jq -r .username)
export WP_DB_PASS=$(echo "$SECRET_JSON" | jq -r .password)
export WP_DB_HOST="$AWS_DB_INSTANCE_ENDPOINT_0"
export WP_DB_NAME="$AWS_DB_INSTANCE_DB_NAME_0"
DB_NAME_PHP=$(php -r 'echo var_export(getenv("WP_DB_NAME"), true);')
DB_USER_PHP=$(php -r 'echo var_export(getenv("WP_DB_USER"), true);')
DB_PASS_PHP=$(php -r 'echo var_export(getenv("WP_DB_PASS"), true);')
DB_HOST_PHP=$(php -r 'echo var_export(getenv("WP_DB_HOST"), true);')
SALTS=$(curl -s https://api.wordpress.org/secret-key/1.1/salt/)

cat > /var/www/html/wp-config.php <<EOF
<?php
define('DB_NAME', $DB_NAME_PHP);
define('DB_USER', $DB_USER_PHP);
define('DB_PASSWORD', $DB_PASS_PHP);
define('DB_HOST', $DB_HOST_PHP);
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');
$SALTS
\$table_prefix = 'wp_';
define('WP_HOME', 'https://sub2.cloudman.pro');
define('WP_SITEURL', 'https://sub2.cloudman.pro');
if (isset(\$_SERVER['HTTP_X_FORWARDED_PROTO']) && \$_SERVER['HTTP_X_FORWARDED_PROTO'] === 'https') {
  \$_SERVER['HTTPS'] = 'on';
}
define('WP_DEBUG', false);
if (!defined('ABSPATH')) {
  define('ABSPATH', __DIR__ . '/');
}
require_once ABSPATH . 'wp-settings.php';
EOF
unset SECRET_JSON WP_DB_PASS DB_PASS_PHP

find /var/www/html -path /var/www/html/wp-content -prune -o -exec chown apache:apache {} +
chmod 640 /var/www/html/wp-config.php
systemctl enable --now php-fpm httpd

EOFUData
)
  vpc_security_group_ids = [aws_security_group.autoscaling_group_wpbench2-asg_group.id]
  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      delete_on_termination = true
      encrypted             = true
      iops                  = 3000
      throughput            = 125
      volume_size           = 8
      volume_type           = "gp3"
    }
  }
  iam_instance_profile {
    name = aws_iam_instance_profile.wpbench2-asg_profile.name
  }
  metadata_options {
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 1
    http_tokens                 = "required"
  }
  tag_specifications {
    resource_type = "volume"
    tags = {
      Name           = "wpbench2-asg"
      State          = "wpbench2"
      Struct8Creator = "Contato Struct"
      Project        = "wpbench2"
    }
  }
  tags = {
    Name           = "wpbench2-lt"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_autoscaling_group" "wpbench2-asg" {
  name                    = "wpbench2-asg"
  default_instance_warmup = 300
  desired_capacity        = 2
  health_check_type       = "ELB"
  max_instance_lifetime   = 0
  max_size                = 6
  metrics_granularity     = "1Minute"
  min_size                = 2
  target_group_arns       = [aws_lb_target_group.wpbench2-tg.arn]
  termination_policies    = ["Default"]
  vpc_zone_identifier     = [aws_subnet.wpbench2-app-a.id, aws_subnet.wpbench2-app-b.id]
  launch_template {
    version = aws_launch_template.wpbench2-lt.latest_version
    id      = aws_launch_template.wpbench2-lt.id
  }
  lifecycle {
    ignore_changes = [desired_capacity]
  }
  tag {
    key                 = "Name"
    propagate_at_launch = true
    value               = "wpbench2-asg"
  }
  tag {
    key                 = "State"
    propagate_at_launch = true
    value               = "wpbench2"
  }
  tag {
    key                 = "Struct8Creator"
    propagate_at_launch = true
    value               = "Contato Struct"
  }
  tag {
    key                 = "Project"
    propagate_at_launch = true
    value               = "wpbench2"
  }
  depends_on = [aws_route_table_association.aws_route_table_association_wpbench2_app_a_wpbench2_rt_app, aws_route.route_wpbench2-rt-app_to_wpbench2-nat_ipv4, aws_route_table_association.aws_route_table_association_wpbench2_app_b_wpbench2_rt_app]
}

resource "aws_autoscaling_policy" "wpbench2-cpu60" {
  autoscaling_group_name    = aws_autoscaling_group.wpbench2-asg.name
  name                      = "wpbench2-cpu60"
  enabled                   = true
  estimated_instance_warmup = 300
  policy_type               = "TargetTrackingScaling"
  target_tracking_configuration {
    disable_scale_in = false
    target_value     = 60
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
  }
}
