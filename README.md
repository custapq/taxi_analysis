# 🚕 Taxi Analytics — dbt Project

โปรเจกต์ dbt สำหรับวิเคราะห์ข้อมูล **Chicago Taxi Trips** จาก BigQuery Public Dataset โดยใช้สถาปัตยกรรม Staging → Mart เพื่อทำความสะอาดข้อมูลและสร้าง data mart สำหรับการวิเคราะห์รายได้และปริมาณการเดินทางรายเดือน

## 📊 Data Source

| Item | Detail |
|------|--------|
| **Source** | BigQuery Public Dataset |
| **Database** | `bigquery-public-data` |
| **Schema** | `chicago_taxi_trips` |
| **Table** | `taxi_trips` |

## 🏗️ Project Architecture

```
models/
├── staging/               # ชั้น Staging (materialized: view)
│   ├── source.yaml        # Source definition — เชื่อมต่อ BigQuery Public Dataset
│   ├── schema.yaml        # Column tests & documentation
│   └── stg_taxi_trips.sql # Clean, deduplicate, filter raw data
│
├── intermediate/          # ชั้น Intermediate (materialized: view)
│   └── (reserved for future use)
│
└── mart/                  # ชั้น Mart (materialized: table)
    ├── schema.yaml              # Column tests & documentation
    ├── mart_monthly_summary.sql # สรุปภาพรวมรายเดือน
    └── mart_revenue_by_company.sql # รายได้แยกตาม company & payment type
```

## 📦 Models

### Staging

#### `stg_taxi_trips`

ทำความสะอาดข้อมูลดิบจาก source โดย:

- **Deduplication** — ใช้ `ROW_NUMBER()` เพื่อเก็บเฉพาะ record ล่าสุดของแต่ละ `unique_key`
- **Null / Invalid Filter** — กรอง trips ที่ `trip_total` เป็น null หรือ ≤ 0 ออก
- **Column Selection** — เลือกเฉพาะ column ที่จำเป็นต่อการวิเคราะห์

**Data Tests:**
- `unique_key` → `unique`, `not_null`
- `trip_total` → `not_null`
- `payment_type` → `accepted_values` (Cash, Credit Card, Mobile, Prcard, etc.)

---

### Mart

#### `mart_monthly_summary`

สรุปข้อมูล Taxi ภาพรวมรายเดือน ประกอบด้วย:

| Metric | Description |
|--------|-------------|
| `total_trips` | จำนวน trips ทั้งหมด |
| `unique_taxis` | จำนวน taxi ที่ไม่ซ้ำ |
| `total_revenue` | รายได้รวม |
| `avg_revenue_per_trip` | รายได้เฉลี่ยต่อ trip |
| `total_miles` / `avg_miles` | ระยะทางรวม / เฉลี่ย |
| `avg_trip_minutes` | เวลาเดินทางเฉลี่ย (นาที) |
| `credit_card_trips` / `cash_trips` | จำนวน trips แยกตามวิธีชำระเงิน |
| `total_tips` / `overall_tip_rate_pct` | ทิปรวม / อัตราทิป (%) |

#### `mart_revenue_by_company`

รายได้รายเดือนแยกตาม **company** และ **payment type** ประกอบด้วย:

| Metric | Description |
|--------|-------------|
| `total_trips` | จำนวน trips |
| `total_fare` / `total_tips` / `total_revenue` | ค่าโดยสาร / ทิป / รายได้รวม |
| `avg_revenue_per_trip` | รายได้เฉลี่ยต่อ trip |
| `avg_miles_per_trip` | ระยะทางเฉลี่ยต่อ trip |
| `avg_minutes_per_trip` | เวลาเดินทางเฉลี่ยต่อ trip (นาที) |
| `tip_rate_pct` | อัตราทิป (%) |

## 🧪 Tests

### Schema Tests (ใน `schema.yaml`)

- **Staging:** `unique`, `not_null`, `accepted_values` บน column หลัก
- **Mart:** `unique`, `not_null` บน key columns

### Custom Data Tests (ใน `tests/`)

| Test | Description |
|------|-------------|
| `assert_possitive_revenue.sql` | ตรวจว่าไม่มี trip ที่มี `trip_total < 0` (revenue ติดลบ) |

## 🚀 Getting Started

### Prerequisites

- Python 3.8+
- dbt-core (`pip install dbt-bigquery`)
- Google Cloud credentials ที่เข้าถึง BigQuery ได้

### Setup

1. **Clone repository**
   ```bash
   git clone https://github.com/custapq/taxi_analysis.git
   cd taxi_analytics
   ```

2. **ตั้งค่า dbt profile** (`~/.dbt/profiles.yml`)
   ```yaml
   taxi_analytics:
     target: dev
     outputs:
       dev:
         type: bigquery
         method: oauth   # หรือ service-account
         project: <your-gcp-project>
         dataset: <your-dataset>
         threads: 4
   ```

3. **ตรวจสอบ connection**
   ```bash
   dbt debug
   ```

### Usage

```bash
# รัน models ทั้งหมด
dbt run

# รัน tests ทั้งหมด
dbt test

# รัน models + tests
dbt build

# สร้างและเปิด documentation
dbt docs generate
dbt docs serve
```

### Useful Commands

```bash
# รันเฉพาะ staging
dbt run --select staging

# รันเฉพาะ mart
dbt run --select mart

# รันเฉพาะ model ที่ระบุ
dbt run --select mart_monthly_summary

# รัน test เฉพาะ model
dbt test --select stg_taxi_trips
```

## 📁 Project Structure

```
taxi_analytics/
├── dbt_project.yml     # dbt project configuration
├── models/
│   ├── staging/        # Data cleaning & deduplication (view)
│   ├── intermediate/   # Business logic transforms (view) — reserved
│   └── mart/           # Final analytics tables (table)
├── tests/              # Custom data tests
├── macros/             # Custom Jinja macros
├── seeds/              # CSV seed files
├── snapshots/          # SCD snapshots
├── analyses/           # Ad-hoc analytical queries
└── target/             # Compiled SQL & artifacts (gitignored)
```

## 🔧 Materialization Strategy

| Layer | Materialization | Rationale |
|-------|----------------|-----------|
| **Staging** | `view` | อ่านจาก source โดยตรง ไม่ต้องเก็บข้อมูลซ้ำ |
| **Intermediate** | `view` | ใช้เป็น logic layer กลาง |
| **Mart** | `table` | ข้อมูลพร้อมใช้งาน query เร็ว เหมาะกับ BI tools |

## 📐 DAG Overview

```mermaid
graph LR
    A[bigquery-public-data.chicago_taxi_trips.taxi_trips] --> B[stg_taxi_trips]
    B --> C[mart_monthly_summary]
    B --> D[mart_revenue_by_company]
```

---

> **Note:** โปรเจกต์นี้เป็นส่วนหนึ่งของการเรียนรู้ dbt (Data Build Tool) สำหรับ Data Engineering
