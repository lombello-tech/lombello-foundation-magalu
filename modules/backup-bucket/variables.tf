variable "name" {
  description = "Name of the bucket. It is unique across the platform and public: do not put a secret or a customer name in it."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.name))
    error_message = "name must have 3 to 63 lowercase letters, digits or hyphens, and start and end with a letter or digit."
  }
}
