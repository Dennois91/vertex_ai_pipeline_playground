# Service Account for running Vertex AI Pipelines
resource "google_service_account" "pipelines_sa" {
  account_id   = "vertex-pipelines-sa"
  display_name = "Vertex AI Pipelines Service Account"
  description  = "Service account for executing ML pipelines in Vertex AI"
}

# IAM roles for the service account
resource "google_project_iam_member" "sa_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.pipelines_sa.email}"
}

resource "google_project_iam_member" "sa_logs_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.pipelines_sa.email}"
}

resource "google_project_iam_member" "sa_monitoring_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.pipelines_sa.email}"
}

# Storage permissions for pipeline artifacts
resource "google_storage_bucket_iam_member" "bucket_admin" {
  bucket = google_storage_bucket.pipeline_bucket.name
  role   = "roles/storage.admin"
  member = "serviceAccount:${google_service_account.pipelines_sa.email}"
}

# Grant log sink writer permission to the bucket
resource "google_storage_bucket_iam_member" "log_sink_writer" {
  bucket = google_storage_bucket.pipeline_bucket.name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.pipeline_logs.writer_identity
}
