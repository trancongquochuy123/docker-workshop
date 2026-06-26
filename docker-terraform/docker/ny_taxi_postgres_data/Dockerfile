# docker network create pg-network   # 1 lần thôi

# Lệnh chạy Postgres
# docker run -d --rm \
#   --name pgdatabase \
#   -e POSTGRES_USER=root \
#   -e POSTGRES_PASSWORD=root \
#   -e POSTGRES_DB=ny_taxi \
#   -v ny_taxi_postgres_data:/var/lib/postgresql/data \
#   -p 5432:5432 \
#   postgres:18

# Lệnh chạy ingestion, dùng Docker network
# docker run --rm \
#   --network=pg-network \
#   taxi_ingest:v001 \
#   --pg-user=root \
#   --pg-pass=root \
#   --pg-host=pgdatabase \
#   --pg-port=5432 \
#   --pg-db=ny_taxi \
#   --target-table=yellow_taxi_data \
#   --url=https://github.com/DataTalksClub/nyc-tlc-data/releases/download/yellow/yellow_tripdata_2021-01.csv.gz

FROM python:3.13-slim

# Pin version uv cụ thể để build reproducible
COPY --from=ghcr.io/astral-sh/uv:0.5.11 /uv /usr/local/bin/uv

WORKDIR /app

ENV UV_NO_CACHE=1 \
    PATH="/app/.venv/bin:$PATH"

# Copy dependency files trước để tận dụng cache
COPY pyproject.toml uv.lock .python-version ./
RUN uv sync --locked

# Copy source code
COPY ingest_data.py .

# Non-root user
RUN useradd --create-home --shell /bin/bash appuser \
    && chown -R appuser:appuser /app
USER appuser

ENTRYPOINT ["uv", "run", "python", "ingest_data.py"]