.PHONY: test build

build-env:
	python3 -m venv .venv
	.venv/bin/pip install poetry
	.venv/bin/poetry install

build-docker:
	docker buildx build --platform=linux/amd64  -t dotlabshq/pagekit:0.2.0 -f Dockerfile . --no-cache
	
run:
	uvicorn pagekit.main:app --host 0.0.0.0 --port 8000 --log-level debug

run-docker:
	docker run -it --rm --env-file .env -p 8000:8000 dotlabshq/pagekit:0.1.1

