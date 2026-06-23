# uv run python ingest_data.py \
#   --pg-user=root \
#   --pg-pass=root \
#   --pg-host=localhost \
#   --pg-port=5432 \
#   --pg-db=ny_taxi \
#   --target-table=yellow_taxi_data \
#   --url=https://github.com/DataTalksClub/nyc-tlc-data/releases/download/yellow/yellow_tripdata_2021-01.csv.gz

import click
import pandas as pd
from sqlalchemy import create_engine
from tqdm import tqdm

dtype = {
    "VendorID": "Int64",
    "passenger_count": "Int64",
    "trip_distance": "float64",
    "RatecodeID": "Int64",
    "store_and_fwd_flag": "string",
    "PULocationID": "Int64",
    "DOLocationID": "Int64",
    "payment_type": "Int64",
    "fare_amount": "float64",
    "extra": "float64",
    "mta_tax": "float64",
    "tip_amount": "float64",
    "tolls_amount": "float64",
    "improvement_surcharge": "float64",
    "total_amount": "float64",
    "congestion_surcharge": "float64"
}

parse_dates = [
    "tpep_pickup_datetime",
    "tpep_dropoff_datetime"
]


@click.command()
@click.option("--pg-user", default="root", help="PostgreSQL user")
@click.option("--pg-pass", default="root", help="PostgreSQL password")
@click.option("--pg-host", default="localhost", help="PostgreSQL host")
@click.option("--pg-port", default=5432, type=int, help="PostgreSQL port")
@click.option("--pg-db", default="ny_taxi", help="PostgreSQL database")
@click.option("--target-table", default="yellow_taxi_data", help="Target table")
@click.option("--chunk-size", default=100000, type=int, help="Chunk size")
@click.option("--url", required=True, help="CSV URL")
def run(
    pg_user,
    pg_pass,
    pg_host,
    pg_port,
    pg_db,
    target_table,
    chunk_size,
    url
):
    engine = create_engine(
        f"postgresql+psycopg://{pg_user}:{pg_pass}@{pg_host}:{pg_port}/{pg_db}"
    )

    df_iter = pd.read_csv(
        url,
        dtype=dtype,
        parse_dates=parse_dates,
        iterator=True,
        chunksize=chunk_size
    )

    first = True

    for df_chunk in tqdm(df_iter, desc="Loading data"):

        if first:
            df_chunk.head(0).to_sql(
                name=target_table,
                con=engine,
                if_exists="replace"
            )
            first = False
            tqdm.write(f"Created table: {target_table}")

        df_chunk.to_sql(
            name=target_table,
            con=engine,
            if_exists="append"
        )

        tqdm.write(f"Inserted {len(df_chunk):,} rows")


if __name__ == "__main__":
    run()

# ### Alternative Approach (Without First Flag)

# first_chunk = next(df_iter)

# first_chunk.head(0).to_sql(
#     name="yellow_taxi_data",
#     con=engine,
#     if_exists="replace"
# )

# print("Table created")

# first_chunk.to_sql(
#     name="yellow_taxi_data",
#     con=engine,
#     if_exists="append"
# )

# print("Inserted first chunk:", len(first_chunk))

# for df_chunk in df_iter:
#     df_chunk.to_sql(
#         name="yellow_taxi_data",
#         con=engine,
#         if_exists="append"
#     )
#     print("Inserted chunk:", len(df_chunk))


