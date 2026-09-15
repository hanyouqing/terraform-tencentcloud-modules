variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "saml_metadata_base64" {
  type        = string
  description = "Optional Base64 IdP metadata; empty skips SAML provider"
  default     = ""
  sensitive   = true
}
