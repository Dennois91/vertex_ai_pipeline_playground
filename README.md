# Vertex AI Pipeline Project

This project i a playground for me to test out vertex Ai Pipeline

## Structure
- `app/` - ML pipeline code (Python + KFP)
- `iac/` - Infrastructure as Code (Terraform)

## Quick Start
1. Set up infrastructure: `cd iac && terraform apply -var-file="dev.tfvars"`
2. Run pipeline: `cd app && python pipeline.py && python submit.py`
