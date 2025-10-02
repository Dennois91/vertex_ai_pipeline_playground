variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "Default region for resources (Vertex AI location must match)"
  type        = string
  default     = "europe-north1"
}

variable "zone" {
  description = "Default zone for resources"
  type        = string
  default     = "europe-north1-a"
}

variable "environment" {
  description = "Environment (dev, staging, prod, ...)"
  type        = string
  default     = "dev"
}

variable "pipeline_bucket_name" {
  description = "GCS bucket to store pipeline artifacts"
  type        = string
  default     = null
}

variable "alert_email" {
  description = "Email address for pipeline alerts (optional)"
  type        = string
  default     = ""
}
