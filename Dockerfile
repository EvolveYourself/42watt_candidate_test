# 42watt data exercise — reproducible dbt + DuckDB environment.
FROM python:3.11-slim

# Keep Python output unbuffered and skip .pyc files for a cleaner image.
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    # dbt looks here for profiles.yml; the project ships one in its root.
    DBT_PROFILES_DIR=/workspace

# git is handy if you want to version your work inside the container.
RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

# Install the toolchain first so it is cached across edits to the project files.
COPY requirements.txt .
RUN pip install -r requirements.txt

# Copy the dbt project into the image. When you run with a bind mount (see README),
# your live working copy is layered on top of this, so your edits persist on the host.
COPY . .

# Smoke test: prove the seeds load cleanly at build time, then leave a pristine
# project so the candidate starts from `dbt seed` themselves.
RUN dbt seed \
    && dbt debug \
    && dbt clean \
    && rm -f /workspace/fortytwo_watt.duckdb

CMD ["bash"]
