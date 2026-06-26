#!/bin/bash
set -e  # dừng ngay nếu có lệnh lỗi

# Tham số mặc định, có thể override khi gọi script
URL="${1:-https://github.com/DataTalksClub/nyc-tlc-data/releases/download/yellow/yellow_tripdata_2021-01.csv.gz}"
TARGET_TABLE="${2:-yellow_taxi_data}"

# Tên network do docker-compose tự tạo, dựa theo "name: ny-taxi-pipeline" trong compose file
NETWORK="ny-taxi-pipeline_default"

echo "Đang ingest từ: $URL"
echo "Vào bảng: $TARGET_TABLE"
echo "Đợi Postgres sẵn sàng..."

MAX_RETRIES=30
count=0
until docker exec pgdatabase pg_isready -U root > /dev/null 2>&1; do
  count=$((count + 1))
  if [ "$count" -ge "$MAX_RETRIES" ]; then
    echo "Lỗi: Postgres không sẵn sàng sau ${MAX_RETRIES}s. Kiểm tra 'docker-compose up -d' đã chạy chưa."
    exit 1
  fi
  sleep 1
done
echo "Postgres đã sẵn sàng."

docker run --rm \
  --network="$NETWORK" \
  taxi_ingest:v001 \
  --pg-user=root \
  --pg-pass=root \
  --pg-host=pgdatabase \
  --pg-port=5432 \
  --pg-db=ny_taxi \
  --target-table="$TARGET_TABLE" \
  --url="$URL"

echo "Hoàn tất."

# Cách dùng:
# ./run_ingest.sh
# ./run_ingest.sh https://github.com/DataTalksClub/nyc-tlc-data/releases/download/yellow/yellow_tripdata_2021-02.csv.gz yellow_taxi_trips