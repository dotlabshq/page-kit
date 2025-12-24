FROM python:3.14-slim

ENV POETRY_VERSION=2.2.1 \
    POETRY_HOME="/opt/poetry" \
    POETRY_VIRTUALENVS_CREATE=false \
    POETRY_NO_INTERACTION=1

ENV PATH="$POETRY_HOME/bin:$PATH"

# Set the working directory in the container
WORKDIR /app

COPY pyproject.toml /app/pyproject.toml

COPY pagekit /app/pagekit

COPY templates /app/templates

RUN pip install uvicorn poetry && poetry install --no-root

# Expose the port the app runs on
EXPOSE 8000

# Run the application
CMD ["uvicorn", "pagekit.main:app", "--host", "0.0.0.0", "--port", "8000"]
