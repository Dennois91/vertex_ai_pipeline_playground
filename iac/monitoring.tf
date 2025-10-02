# Notification channel for email alerts (optional)
resource "google_monitoring_notification_channel" "email" {
  count        = var.alert_email != "" ? 1 : 0
  display_name = "ML Pipeline Email Notifications"
  type         = "email"

  labels = {
    email_address = var.alert_email
  }

  description = "Email notifications for ML pipeline alerts"
}

# Alert policy for pipeline failures
resource "google_monitoring_alert_policy" "pipeline_failure" {
  display_name = "ML Pipeline Failure Alert"
  combiner     = "OR"
  enabled      = true

  conditions {
    display_name = "Pipeline Failed"

    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/PipelineJob\" AND metric.type=\"aiplatform.googleapis.com/pipeline_job/completion_count\" AND metric.label.final_status=\"FAILED\""
      comparison      = "COMPARISON_GT"
      threshold_value = 0
      duration        = "60s"

      aggregations {
        alignment_period     = "300s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_SUM"
      }

      trigger {
        count = 1
      }
    }
  }

  alert_strategy {
    auto_close = "604800s" # 7 days
  }

  notification_channels = var.alert_email != "" ? [google_monitoring_notification_channel.email[0].name] : []

  documentation {
    content = "This alert fires when a Vertex AI pipeline fails. Check the Vertex AI console for details."
  }
}

# Alert policy for long-running pipelines
resource "google_monitoring_alert_policy" "pipeline_duration" {
  display_name = "ML Pipeline Long Duration Alert"
  combiner     = "OR"
  enabled      = true

  conditions {
    display_name = "Pipeline Running Too Long"

    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/PipelineJob\" AND metric.type=\"aiplatform.googleapis.com/pipeline_job/duration\""
      comparison      = "COMPARISON_GT"
      threshold_value = 1800 # 30 minutes
      duration        = "300s"

      aggregations {
        alignment_period   = "300s"
        per_series_aligner = "ALIGN_MAX"
      }

      trigger {
        count = 1
      }
    }
  }

  alert_strategy {
    auto_close = "86400s" # 1 day
  }

  notification_channels = var.alert_email != "" ? [google_monitoring_notification_channel.email[0].name] : []

  documentation {
    content = "This alert fires when a pipeline runs longer than 30 minutes."
  }
}
