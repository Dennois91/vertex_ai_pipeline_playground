terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

terraform {
  backend "gcs" {
    bucket = "terraform-state-dennis-playground"
    prefix = "vertex_ai_pipeline"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
