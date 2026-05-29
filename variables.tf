variable "domain_name" {
  description = "Main domain name"
  type        = string
  default     = "originbrazil.com"
}

variable "origin_domain" {
  description = "Digital Ocean Origin (domain or IP)"
  type        = string
  default     = "originbrazil.com"
}

variable "environment" {
  default = "production"
}

variable "tags" {
  type    = map(string)
  default = {}
}
