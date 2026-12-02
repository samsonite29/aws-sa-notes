output "key_name" {
  description = "The key pair name registered in AWS."
  value       = aws_key_pair.this.key_name
}

output "key_pair_id" {
  description = "The key pair ID registered in AWS."
  value       = aws_key_pair.this.key_pair_id
}

output "public_key_openssh" {
  description = "The generated public key in OpenSSH format."
  value       = tls_private_key.this.public_key_openssh
}

output "private_key_openssh" {
  description = "The generated private key in OpenSSH format."
  value       = tls_private_key.this.private_key_openssh
  sensitive   = true
}

output "private_key_path" {
  description = "The local file path where the private key was saved."
  value       = var.save_local_file ? local_sensitive_file.private_key[0].filename : null
}