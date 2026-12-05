resource "aws_efs_access_point" "ap_wpbench2-asg_wpbench2-efs" {
  file_system_id = aws_efs_file_system.wpbench2-efs.id
  posix_user {
    gid = 48
    uid = 48
  }
  root_directory {
    path = "/wp-content"
    creation_info {
      owner_gid   = 48
      owner_uid   = 48
      permissions = "0755"
    }
  }
  tags = {
    Name           = "ap_wpbench2-asg_wpbench2-efs"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_efs_file_system" "wpbench2-efs" {
  encrypted       = true
  throughput_mode = "elastic"
  tags = {
    Name           = "wpbench2-efs"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_efs_mount_target" "mt_wpbench2-efs_wpbench2-app-a" {
  file_system_id  = aws_efs_file_system.wpbench2-efs.id
  subnet_id       = aws_subnet.wpbench2-app-a.id
  security_groups = [aws_security_group.efs_file_system_wpbench2-efs_group.id]
}

resource "aws_efs_mount_target" "mt_wpbench2-efs_wpbench2-app-b" {
  file_system_id  = aws_efs_file_system.wpbench2-efs.id
  subnet_id       = aws_subnet.wpbench2-app-b.id
  security_groups = [aws_security_group.efs_file_system_wpbench2-efs_group.id]
}
