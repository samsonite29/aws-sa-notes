resource "tls_private_key" "this" {
  algorithm = var.algorithm
  rsa_bits  = var.algorithm == "RSA" ? var.rsa_bits : null
}

resource "aws_key_pair" "this" {
  key_name   = var.key_name
  public_key = tls_private_key.this.public_key_openssh
}

resource "local_sensitive_file" "private_key" {
  count = var.save_local_file ? 1 : 0

  content         = tls_private_key.this.private_key_openssh
  filename        = "${var.output_directory}/${var.key_name}.pem"
  file_permission = "0400"
}