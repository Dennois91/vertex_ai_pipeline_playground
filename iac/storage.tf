# GCS bucket for pipeline artifacts and logs
resource "google_storage_bucket" "pipeline_bucket" {
  name                        = var.pipeline_bucket_name
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true

  # Versioning for artifact history
  versioning {
    enabled = true
  }

  # Lifecycle rules to manage costs
  lifecycle_rule {
    condition {
      age = 90
    }
    action {
      type = "Delete"
    }
  }

  # Labels for organization
  labels = {
    environment = var.environment
    purpose     = "ml-pipeline-artifacts"
  }
}
