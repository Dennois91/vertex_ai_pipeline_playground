import os
from google.cloud import aiplatform

PROJECT_ID = os.getenv("PROJECT_ID")
LOCATION = os.getenv("LOCATION")
PIPELINE_ROOT = os.getenv("PIPELINE_ROOT")

# Requires pipeline.json compiled by pipeline.py
PIPELINE_SPEC_PATH = os.path.join(os.path.dirname(__file__), "pipeline.json")

if __name__ == "__main__":
    assert PROJECT_ID, "Set GOOGLE_CLOUD_PROJECT env var"
    assert PIPELINE_ROOT, "Set PIPELINE_ROOT=gs://<your-bucket>"
    assert LOCATION, "Set LOCATION env var"


aiplatform.init(project=PROJECT_ID, location=LOCATION, staging_bucket=PIPELINE_ROOT)


job = aiplatform.PipelineJob(
    display_name="random-data-summary",
    template_path=PIPELINE_SPEC_PATH,
    pipeline_root=PIPELINE_ROOT,
    parameter_values={"n": 250},
    enable_caching=True,
)

job.run(sync=True)

print("Pipeline run submitted.")
