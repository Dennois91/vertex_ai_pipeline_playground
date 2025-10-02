# Log sink for pipeline logs
resource "google_logging_project_sink" "pipeline_logs" {
  name        = "ml-pipeline-logs-sink"
  destination = "storage.googleapis.com/${google_storage_bucket.pipeline_bucket.name}"

  # Filter for Vertex AI Pipeline logs
  filter = <<-EOT
    resource.type="aiplatform.googleapis.com/PipelineJob"
    OR
    (resource.type="k8s_container" AND resource.labels.cluster_name=~"^vertex-ai-.*")
  EOT

  description = "Sink for ML pipeline execution logs"

  unique_writer_identity = true
}

# Log sink for custom application logs from components
resource "google_logging_project_sink" "component_logs" {
  name        = "ml-component-logs-sink"
  destination = "storage.googleapis.com/${google_storage_bucket.pipeline_bucket.name}"

  # Filter for logs from pipeline components
  filter = <<-EOT
    resource.type="k8s_container" 
    AND jsonPayload.component_name!=""
    AND labels."k8s-pod/pipelines.kubeflow.org/pipelinename"!=""
  EOT

  description = "Sink for ML component execution logs"

  unique_writer_identity = true
}
