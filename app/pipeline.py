from kfp import dsl
from kfp.dsl import component, Input, Output, Artifact


@component(
    base_image="python:3.11-slim",
    packages_to_install=[
        "pandas",
        "numpy",
        "google-cloud-monitoring",
        "google-cloud-logging",
    ],
    # Resource limits to control costs
    cpu_limit="1.0",  # Max 1 CPU core
    memory_limit="2Gi",  # Max 2GB RAM
    cpu_request="0.5",  # Request 0.5 CPU core
    memory_request="1Gi",  # Request 1GB RAM
)
def generate_data(output_dataset: Output[Artifact], n: int = 100):
    import numpy as np
    import pandas as pd
    import os
    import time
    import logging

    # Set up structured logging
    logging.basicConfig(level=logging.INFO)
    logger = logging.getLogger(__name__)

    start_time = time.time()
    logger.info(f"Starting data generation with n={n}")

    # Generate data
    arr = np.random.randn(n)
    df = pd.DataFrame({"value": arr})

    # Calculate some data quality metrics
    mean_val = float(df["value"].mean())
    std_val = float(df["value"].std())
    null_count = int(df["value"].isnull().sum())

    logger.info(
        f"Data quality - Mean: {mean_val:.4f}, Std: {std_val:.4f}, Nulls: {null_count}"
    )

    # Save data
    out_path = os.path.join(output_dataset.path, "data.csv")
    os.makedirs(output_dataset.path, exist_ok=True)
    df.to_csv(out_path, index=False)

    # Log completion metrics
    duration = time.time() - start_time
    file_size = os.path.getsize(out_path)

    logger.info(
        f"Data generation completed - Duration: {duration:.2f}s, File size: {file_size} bytes, Rows: {n}"
    )
    print(f"✅ Generated {n} rows in {duration:.2f}s - Mean: {mean_val:.4f}")


@component(
    base_image="python:3.11-slim",
    packages_to_install=[
        "pandas",
        "numpy",
        "google-cloud-monitoring",
        "google-cloud-logging",
    ],
    # Resource limits to control costs
    cpu_limit="1.0",  # Max 1 CPU core
    memory_limit="2Gi",  # Max 2GB RAM
    cpu_request="0.5",  # Request 0.5 CPU core
    memory_request="1Gi",  # Request 1GB RAM
)
def summarize_data(input_dataset: Input[Artifact]) -> float:
    import pandas as pd
    import os
    import time
    import logging

    # Set up structured logging
    logging.basicConfig(level=logging.INFO)
    logger = logging.getLogger(__name__)

    start_time = time.time()
    logger.info("Starting data summarization")

    # Read and process data
    in_path = os.path.join(input_dataset.path, "data.csv")

    if not os.path.exists(in_path):
        logger.error(f"Input file not found: {in_path}")
        raise FileNotFoundError(f"Input file not found: {in_path}")

    file_size = os.path.getsize(in_path)
    logger.info(f"Reading file: {in_path} ({file_size} bytes)")

    df = pd.read_csv(in_path)

    # Calculate comprehensive statistics
    row_count = len(df)
    mean = float(df["value"].mean())
    median = float(df["value"].median())
    std = float(df["value"].std())
    min_val = float(df["value"].min())
    max_val = float(df["value"].max())

    duration = time.time() - start_time

    # Log comprehensive results
    stats = {
        "rows": row_count,
        "mean": mean,
        "median": median,
        "std": std,
        "min": min_val,
        "max": max_val,
        "processing_time": duration,
    }

    logger.info(f"Data summary completed: {stats}")
    print(
        f"✅ Processed {row_count} rows in {duration:.2f}s - Mean: {mean:.4f}, Std: {std:.4f}"
    )

    return mean


@dsl.pipeline(name="random-data-summary-pipeline")
def pipeline(n: int = 100):
    a = generate_data(n=n)
    b = summarize_data(input_dataset=a.outputs["output_dataset"])


if __name__ == "__main__":
    from kfp import compiler

    compiler.Compiler().compile(
        pipeline_func=pipeline,
        package_path="pipeline.json",
    )
    print("Wrote pipeline.json")
