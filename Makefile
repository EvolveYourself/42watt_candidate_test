IMAGE := 42watt-exercise
# --provenance=false keeps the build a plain, runnable image. Without it, Docker setups
# that use the containerd image store produce an attestation manifest that can't be run.
BUILD_FLAGS := --provenance=false --sbom=false
RUN := docker run --rm -v "$(CURDIR)":/workspace $(IMAGE)

.PHONY: build shell seed run test build-all

## Build the image
build:
	docker build $(BUILD_FLAGS) -t $(IMAGE) .

## Open an interactive shell in the container (edits persist on your host)
shell: build
	docker run --rm -it -v "$(CURDIR)":/workspace $(IMAGE)

## Load the raw seeds into DuckDB
seed: build
	$(RUN) dbt seed

## Build all models
run: build
	$(RUN) dbt run

## Run tests
test: build
	$(RUN) dbt test

## seed + run + test in dependency order
build-all: build
	$(RUN) dbt build
