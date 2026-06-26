# NY Taxi Pipeline — Setup Postgres + pgAdmin + Ingestion bằng Docker

Hướng dẫn chạy từ đầu đến cuối, đã sửa các lỗi gặp phải trong quá trình debug thực tế (mount path sai cho Postgres 18, conflict container/volume cũ, nhầm cú pháp `docker run` vs `docker`).

---

## 0. Yêu cầu trước khi bắt đầu

- Docker đã cài và đang chạy (`docker --version` để kiểm tra).
- Đã có file `Dockerfile`, `ingest_data.py`, `pyproject.toml`, `uv.lock`, `.python-version` trong thư mục `pipeline/`.
- Mở 1 terminal duy nhất, **paste từng lệnh một**, đợi lệnh trước chạy xong rồi mới paste lệnh sau (tránh lỗi dính lệnh khi paste nhiều dòng liên tiếp).

---

## 1. Dọn sạch môi trường cũ (nếu đã từng chạy trước đó)

Bỏ qua phần này nếu đây là lần chạy đầu tiên.

```bash
docker stop pgdatabase pgadmin
docker rm pgdatabase pgadmin
docker volume rm ny_taxi_postgres_data pgadmin_data
docker network rm pg-network
```

Không sao nếu lệnh báo lỗi "no such container/volume/network" — nghĩa là thứ đó chưa tồn tại, không cần xóa.

Kiểm tra đã sạch:
```bash
docker ps -a
docker volume ls
docker network ls
```

---

## 2. Tạo network

```bash
docker network create pg-network
```

Network này cho phép các container "thấy" và gọi nhau bằng **tên container**, thay vì phải biết IP nội bộ (IP container đổi mỗi lần restart).

---

## 3. Chạy Postgres

```bash
docker run -d \
  --name pgdatabase \
  --network=pg-network \
  -e POSTGRES_USER=root \
  -e POSTGRES_PASSWORD=root \
  -e POSTGRES_DB=ny_taxi \
  -v ny_taxi_postgres_data:/var/lib/postgresql \
  -p 5432:5432 \
  postgres:18
```

> ⚠️ **Điểm quan trọng dễ sai nhất**: mount path là `/var/lib/postgresql` — **KHÔNG** có `/data` ở cuối. Postgres bản 18 trở lên đổi cấu trúc thư mục lưu data, tự tạo subdirectory theo version bên trong `/var/lib/postgresql`. Nếu mount vào `/var/lib/postgresql/data` (cách cũ của Postgres ≤17), container sẽ **exit ngay với lỗi** liên quan `pg_ctlcluster`.

Kiểm tra log để chắc chắn chạy thành công:
```bash
docker logs pgdatabase
```
Phải thấy dòng cuối: `database system is ready to accept connections`

Nếu container exit (`docker ps -a` thấy `Exited`), xem log để biết lý do — đừng dùng `--rm` ở bước này để log/container không bị tự xóa khi crash, gây khó debug.

---

## 4. Chạy pgAdmin

```bash
docker run -d \
  --name pgadmin \
  --network=pg-network \
  -e PGADMIN_DEFAULT_EMAIL="admin@admin.com" \
  -e PGADMIN_DEFAULT_PASSWORD="root" \
  -v pgadmin_data:/var/lib/pgadmin \
  -p 8085:80 \
  dpage/pgadmin4
```

Kiểm tra cả 2 container đang chạy:
```bash
docker ps
```
Phải thấy cả `pgdatabase` và `pgadmin` ở trạng thái `Up`.

### Đăng ký Postgres server trong pgAdmin

1. Mở browser: `http://localhost:8085`
2. Login: `admin@admin.com` / `root`
3. Right-click **Servers** → **Register** → **Server**
4. Tab **General** → Name: `Local Docker` (tuỳ ý đặt)
5. Tab **Connection**:
   - Host: `pgdatabase` (đúng tên container Postgres — không phải `localhost`)
   - Port: `5432`
   - Username: `root`
   - Password: `root`
6. **Save**

> pgAdmin chạy *bên trong* network Docker, nên nó resolve hostname `pgdatabase` qua DNS nội bộ của Docker — không liên quan gì đến `localhost` trên máy bạn.

---

## 5. Build image cho script ingestion

```bash
cd pipeline
docker build -t taxi_ingest:v001 .
```

Build lại lệnh này **mỗi khi bạn sửa** `ingest_data.py`, `Dockerfile`, hoặc dependencies — image cũ không tự cập nhật.

---

## 6. Chạy ingestion (đẩy dữ liệu vào Postgres)

```bash
docker run --rm \
  --network=pg-network \
  taxi_ingest:v001 \
  --pg-user=root \
  --pg-pass=root \
  --pg-host=pgdatabase \
  --pg-port=5432 \
  --pg-db=ny_taxi \
  --target-table=yellow_taxi_data \
  --url=https://github.com/DataTalksClub/nyc-tlc-data/releases/download/yellow/yellow_tripdata_2021-01.csv.gz
```

Điều kiện bắt buộc: `pgdatabase` phải đang **Up** và đã in dòng "ready to accept connections" trước khi chạy lệnh này.

---

## 7. Kiểm tra dữ liệu đã vào DB

```bash
docker run -it --rm \
  --network=pg-network \
  postgres:18 \
  psql -h pgdatabase -U root -d ny_taxi -c "SELECT COUNT(*) FROM yellow_taxi_data;"
```
Nhập password `root` khi được hỏi. Hoặc xem trực tiếp qua pgAdmin: `Local Docker` → `Databases` → `ny_taxi` → `Schemas` → `public` → `Tables`.

---

## Sơ đồ luồng tổng quan

```
docker network create pg-network
            │
            ▼
   ┌─────────────────┐        ┌──────────────┐
   │   pgdatabase     │        │   pgadmin    │
   │  (postgres:18)   │◄──────►│ (web UI :8085)│
   └─────────────────┘ pg-network └──────────────┘
            │  phải "ready to accept
            │   connections" trước
            ▼
   ┌─────────────────────┐
   │  docker build        │
   │  taxi_ingest:v001    │
   └─────────────────────┘
            │ docker run (--pg-host=pgdatabase)
            ▼
   dữ liệu INSERT vào bảng yellow_taxi_data
            │
            ▼
   verify bằng psql hoặc pgAdmin
```

---

## Bảng lỗi thường gặp

| Lỗi | Nguyên nhân | Cách tránh |
|---|---|---|
| Container Postgres exit ngay, log nói về `pg_ctlcluster` / "PostgreSQL data in ... unused mount" | Mount sai path: dùng `/var/lib/postgresql/data` thay vì `/var/lib/postgresql` cho Postgres 18+ | Luôn mount đúng `/var/lib/postgresql` cho v18+ |
| `connection refused` / `could not connect to server` | Chạy ingestion ngay sau khi vừa `docker run` Postgres, chưa kịp init xong | Đợi log "ready to accept connections" trước khi chạy tiếp |
| `failed to resolve host 'pgdatabase'` | pgAdmin hoặc Postgres không cùng `--network=pg-network` | Kiểm tra bằng `docker network inspect pg-network`, đảm bảo cả 2 container có mặt |
| `port is already allocated` | Container cũ (có thể tên khác) đang chiếm port đó | `docker ps -a`, tìm container theo cột PORTS, `docker stop`/`docker rm` |
| `the container name "/x" is already in use` | Container cùng tên đã tồn tại (dù đã exit, chưa bị xóa) | `docker rm <tên>` rồi chạy lại |
| `unknown flag: --rm` khi gõ `docker --rm ...` | `--rm` là flag của `docker run`, không phải của `docker` gốc | Cú pháp đúng: `docker run --rm ...` |
| Image cũ, sửa code không thấy hiệu lực | Quên build lại image sau khi sửa `ingest_data.py` | `docker build -t taxi_ingest:v001 .` lại mỗi lần sửa code |

---

## Dọn dẹp sau khi xong (cleanup)

```bash
docker stop pgdatabase pgadmin
docker rm pgdatabase pgadmin
docker volume rm ny_taxi_postgres_data pgadmin_data   # mất toàn bộ data, chỉ chạy nếu chắc chắn
docker network rm pg-network
```

---

# Phần lý thuyết: Volume, Network, và các cú pháp Docker

## 1. Container là gì (nhắc lại nhanh)

Một **container** là một process chạy cô lập, đóng gói sẵn code + dependencies + filesystem riêng, dựa trên một **image** (bản snapshot bất biến). Mỗi lần `docker run` là tạo ra **một container mới** từ image — container đó có filesystem riêng, tách biệt hoàn toàn với host và với các container khác, trừ khi bạn chủ động kết nối chúng (qua volume hoặc network).

Container là **stateless** theo nghĩa: nếu bạn không dùng volume, mọi dữ liệu ghi vào trong quá trình container chạy sẽ **mất hoàn toàn** khi container bị xóa (`docker rm`).

---

## 2. Volume — lưu trữ dữ liệu bền vững

### Định nghĩa
**Volume** là một vùng lưu trữ được Docker quản lý, tồn tại **độc lập với vòng đời container**. Container có thể bị xóa và tạo lại, nhưng data trong volume vẫn còn.

### Tại sao cần volume?
Postgres ghi toàn bộ dữ liệu bảng, index, transaction log vào filesystem bên trong container, ở đường dẫn `/var/lib/postgresql`. Nếu không gắn volume, dữ liệu đó nằm trong **writable layer** của container — biến mất khi container bị `docker rm`.

### Cú pháp
```bash
-v <volume_name>:<path_trong_container>
```

Ví dụ trong project của bạn:
```bash
-v ny_taxi_postgres_data:/var/lib/postgresql
```
Nghĩa là: tạo (hoặc dùng lại nếu đã có) một volume tên `ny_taxi_postgres_data`, và mount nó vào đường dẫn `/var/lib/postgresql` **bên trong** container Postgres. Mọi file Postgres ghi vào đường dẫn đó thực chất được ghi vào volume — nằm ngoài lifecycle của container.

### Named volume vs Bind mount

| Loại | Cú pháp | Quản lý bởi | Khi dùng |
|---|---|---|---|
| **Named volume** | `tên_volume:/path` | Docker (lưu ở vị trí nội bộ Docker, bạn không cần biết chính xác ở đâu trên host) | Mặc định cho production, dễ backup/restore qua `docker volume` commands |
| **Bind mount** | `/path/host:/path/container` | Bạn tự quản lý, map trực tiếp vào 1 thư mục thật trên máy | Khi cần xem/sửa file trực tiếp từ host, hoặc share code giữa host và container (dev) |

### Các lệnh volume hay dùng
```bash
docker volume ls                      # liệt kê tất cả volume
docker volume inspect ny_taxi_postgres_data   # xem chi tiết (path thật trên host, driver, v.v.)
docker volume rm ny_taxi_postgres_data        # xóa volume (mất data vĩnh viễn)
docker volume prune                   # xóa tất cả volume không được container nào dùng
```

### Bài học thực tế từ buổi debug của bạn
Bạn gặp lỗi vì Postgres 18 đổi cấu trúc lưu trữ — version cũ mount `/var/lib/postgresql/data`, version mới mount thẳng `/var/lib/postgresql`. Khi volume đã có data theo format cũ mà bạn mount theo path mới (hoặc ngược lại), Postgres phát hiện data "lạ" và từ chối khởi động để tránh corrupt data. Đây là lý do bạn phải `docker volume rm` để xóa sạch rồi tạo lại đúng path.

---

## 3. Network — kết nối container với nhau

### Định nghĩa
**Network** trong Docker là một mạng ảo riêng, cho phép các container trong cùng network **gọi nhau bằng tên container** thông qua DNS nội bộ của Docker, mà không cần biết IP.

### Tại sao cần network riêng (không dùng default)?
Mặc định, mỗi container chạy trong network `bridge` — các container trong `bridge` **không tự động resolve được tên nhau** (phải biết IP, mà IP có thể đổi). Khi bạn tạo network riêng (`docker network create pg-network`) và chạy container với `--network=pg-network`, Docker tự cấu hình DNS để các container trong network đó gọi nhau bằng `--name`.

Đây là lý do `--pg-host=pgdatabase` hoạt động: container ingestion và container Postgres cùng nằm trong `pg-network`, nên tên `pgdatabase` được resolve thành IP nội bộ tương ứng.

### Cú pháp cơ bản
```bash
docker network create <tên_network>          # tạo network mới
docker run --network=<tên_network> ...        # chạy container, gắn vào network đó
docker network connect <tên_network> <container>  # gắn network vào container ĐANG CHẠY (không cần restart)
docker network disconnect <tên_network> <container>  # gỡ container khỏi network
```

### Các lệnh network hay dùng để debug
```bash
docker network ls                         # liệt kê tất cả network
docker network inspect pg-network         # xem chi tiết: container nào đang trong network này
```
Lệnh `inspect` rất quan trọng khi debug lỗi `host not found` — nó cho biết chính xác container nào thực sự nằm trong network, thay vì đoán qua lệnh `docker run` đã gõ (lệnh gõ sai cú pháp không báo lỗi network, nhưng container có thể không vào đúng network như ý).

### 3 network mặc định luôn tồn tại (không phải lỗi)
```
bridge   — network mặc định khi không chỉ định --network
host     — container dùng chung network namespace với host (không cách ly)
none     — container không có network
```
Khi bạn chạy `docker network ls` và thấy 3 network này dù chưa tạo gì, đó là bình thường — chúng do Docker tự tạo sẵn.

### Network hoạt động trong dự án của bạn như thế nào

```
pg-network (do bạn tạo)
├── pgdatabase   (postgres:18)   — lắng nghe port 5432 nội bộ
├── pgadmin      (pgadmin4)     — gọi pgdatabase:5432 để query
└── taxi_ingest  (container tạm, chạy 1 lần rồi exit) — gọi pgdatabase:5432 để INSERT data
```

Ba container này **không cần biết IP** của nhau — chỉ cần cùng `--network=pg-network` và dùng đúng `--name` (hoặc `--pg-host=` tương ứng) là gọi được nhau.

---

## 4. Tổng hợp cú pháp `docker run` quan trọng

| Flag | Ý nghĩa | Ví dụ |
|---|---|---|
| `-d` | Chạy ở chế độ **detached** (chạy nền), trả lại terminal ngay | `docker run -d postgres:18` |
| `-it` | Chạy **interactive** + giữ terminal mở (gõ lệnh vào container được) | `docker run -it ubuntu bash` |
| `--rm` | Tự động **xóa container** ngay khi nó dừng/exit | `docker run --rm taxi_ingest:v001` |
| `--name <tên>` | Đặt tên cố định cho container (thay vì tên ngẫu nhiên Docker tự sinh) | `--name pgdatabase` |
| `-e KEY=VALUE` | Set **environment variable** bên trong container | `-e POSTGRES_USER=root` |
| `-v vol:/path` | Gắn **volume** vào container | `-v ny_taxi_postgres_data:/var/lib/postgresql` |
| `-p host:container` | **Port mapping** — map port host vào port container | `-p 5432:5432` (host:container) |
| `--network=<tên>` | Gắn container vào **network** cụ thể | `--network=pg-network` |
| `--entrypoint=<cmd>` | Ghi đè lệnh khởi động mặc định của image | `--entrypoint=bash` |

### Lưu ý về `-d` + `--rm` dùng cùng nhau
Khi kết hợp `-d --rm`: container chạy nền, và **tự xóa khi exit** — kể cả khi exit do lỗi (crash). Điều này **nguy hiểm khi debug**, vì container biến mất ngay sau khi crash, bạn không kịp xem `docker logs`. Khuyến nghị: **bỏ `--rm`** trong lúc đang setup/debug, chỉ thêm lại khi đã chắc chắn container chạy ổn định.

### Lưu ý về thứ tự tham số
Trong `docker run [OPTIONS] <image> [COMMAND] [ARGS...]`:
- Mọi flag (`-d`, `-e`, `-v`, `-p`, `--network`, ...) phải đặt **trước** tên image.
- Mọi thứ sau tên image được hiểu là **command/arguments truyền cho entrypoint của container**, không phải flag của `docker run`.

Ví dụ trong bước ingestion:
```bash
docker run --rm --network=pg-network taxi_ingest:v001 \
  --pg-user=root --pg-host=pgdatabase ...
```
`--rm` và `--network` là flag của `docker run`. `--pg-user`, `--pg-host`, ... là argument truyền vào script `ingest_data.py` (thông qua `ENTRYPOINT` đã định nghĩa trong Dockerfile) — **không phải** flag của Docker.

---

## 5. Checklist nhanh khi gặp lỗi tương tự trong tương lai

1. `docker ps -a` — container có đang chạy không, exit code là gì?
2. `docker logs <container>` — log nói gì? (luôn xem trước khi đoán)
3. `docker network inspect pg-network` — đúng container đã vào network chưa?
4. `docker volume inspect <volume>` — volume có tồn tại, path đúng chưa?
5. Kiểm tra lại path mount có khớp với version image đang dùng không (đặc biệt Postgres 18+).