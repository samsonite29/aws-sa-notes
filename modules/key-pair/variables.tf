variable "key_name" {
  description = "The name of the key pair in AWS."
  type        = string
}

variable "algorithm" {
  description = "The encryption algorithm to use (e.g., ED25519, RSA)."
  type        = string
  default     = "ED25519"
}

variable "rsa_bits" {
  description = "The size of the RSA key to generate (only used if algorithm is RSA)."
  type        = number
  default     = 4096
}

variable "save_local_file" {
  description = "Whether to save the private key locally as a .pem file."
  type        = bool
  default     = true
}

variable "output_directory" {
  description = "The directory path where the private key .pem file will be saved."
  type        = string
  default     = "."
}