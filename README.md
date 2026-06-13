# IIR Project - Integrált Informatikai Rendszer (Data Engineering Environment)

## 📋 Projekt Leírása

Ez egy konténerizált data engineering rendszer, amely bemutató egy skálázható, integrált informatikai infrastruktúrát.

## 🏗️ Rendszer Komponensei

### 1. **PostgreSQL** (Adatbázis)
- Port: `5432`
- User: `iiruser`
- Password: `iir_secure_pass_2024`
- Database: `iir_datawarehouse`

### 2. **Apache Spark + Jupyter** (Adatfeldolgozás)
- Port: `8888` (Jupyter)
- Port: `4040` (Spark UI)
- Pyspark notebooks az adatok elemzéséhez

### 3. **Apache Airflow** (ETL Orchestráció)
- Port: `8080`
- DAG-ok automatikus adatfeldolgozáshoz
- PostgreSQL-hez kapcsolódik

### 4. **Apache Superset** (Vizualizáció)
- Port: `8501`
- Interaktív dashboardok
- PostgreSQL adatokból vizualizál

### 5. **Prometheus** (Monitoring)
- Port: `9090`
- Metrikák gyűjtése

### 6. **Grafana** (Monitoring Dashboard)
- Port: `3000`
- Prometheus-hoz kapcsolódik
- Admin: `admin` / `admin`

## 🚀 Indítás - GitHub Codespace-ben

### 1. Repository klónozása
```bash
cd ~/
git clone https://github.com/SZTAMAS02/iir-project.git
cd iir-project
```

### 2. Docker Compose indítása
```bash
docker-compose up -d
```

### 3. Szolgáltatások elérhetősége
Várj 30-60 másodpercet, hogy az összes szolgáltatás elinduljon:

| Szolgáltatás | URL | Felhasználó | Jelszó |
|---|---|---|---|
| Jupyter (Spark) | http://localhost:8888 | - | - |
| Spark UI | http://localhost:4040 | - | - |
| Airflow | http://localhost:8080 | airflow | airflow |
| Superset | http://localhost:8501 | admin | admin |
| Prometheus | http://localhost:9090 | - | - |
| Grafana | http://localhost:3000 | admin | admin |
| PostgreSQL | localhost:5432 | iiruser | iir_secure_pass_2024 |

### 4. Demo adatok betöltése
```bash
# Csatlakozás PostgreSQL-hez
psql -h localhost -U iiruser -d iir_datawarehouse

# SQL parancsok futtatása az init.sql-ből
\i postgres/init.sql
```

### 5. Airflow DAG aktiválása
```bash
# SSH-zzon az Airflow konténerbe
docker exec -it iir_airflow /bin/bash

# DAG-ok listázása
airflow dags list

# DAG trigger
airflow dags trigger demo_etl_pipeline
```

## 📁 Projektstruktúra

```
iir-project/
├── docker-compose.yml          # Összes service konfig
├── README.md                   # Ez a dokumentáció
├── postgres/
│   └── init.sql               # PostgreSQL inicializálás
├── airflow/
│   ├── dags/
│   │   └── demo_etl_pipeline.py
│   ├── logs/
│   └── plugins/
├── spark/
│   └── notebooks/             # Jupyter notebookok
├── prometheus/
│   └── prometheus.yml         # Prometheus config
└── demo-data/
    └── sample_data.csv        # Demo adatok
```

## 🔧 Hasznos Parancsok

### Konténerek állapota
```bash
docker-compose ps
```

### Naplók megtekintése
```bash
docker-compose logs -f postgres
docker-compose logs -f airflow
docker-compose logs -f spark
```

### Konténer leállítása
```bash
docker-compose down
```

### Összes adat törlése (fresh start)
```bash
docker-compose down -v
```

## 📊 Adatáramlás

1. **CSV betöltés** → Demo-data mappaból
2. **PostgreSQL tárhelyezés** → init.sql-vel
3. **Spark feldolgozás** → Jupyter notebookkal
4. **Airflow orchestráció** → DAG-ok futtatása
5. **Superset vizualizáció** → Dashboardok
6. **Grafana monitoring** → Rendszer health

## 🎯 Milyen problémát old meg?

Ez a rendszer szimulálja egy **nagyvállalati data engineering csapatának** munkafolyamatát:
- Több forrásból származó adatok gyűjtése
- Adatfeldolgozás és transzformáció (ETL)
- Adatok tárolása és elemzése
- Real-time vizualizáció és monitoring
- Automatizálás és orchestráció

## 💡 Bővítési lehetőségek

- ✅ Apache NiFi hozzáadása (adatbevitel)
- ✅ InfluxDB hozzáadása (idősorok)
- ✅ Elasticsearch + Kibana (log analytics)
- ✅ Kafka integrálás (streaming adatok)
- ✅ dbt (data build tool) integrálás
- ✅ Great Expectations (adatvalidáció)

## 📝 Megjegyzések

- A rendszer **semmiféle előzetes konfigurációt nem igényel**
- Egyetlen parancs indít minden szolgáltatást: `docker-compose up -d`
- Az összes komponens hálózaton keresztül kommunikál
- Health checks biztosítják a helyes sorrendet

## 🐛 Hibaelhárítás

### Port már használatban van
```bash
# Keress meg és állíts le más konténereket
docker ps
docker stop <container_id>
```

### Airflow nem indul
```bash
# Adatbázis migrálás
docker exec iir_airflow airflow db migrate
```

### PostgreSQL kapcsolati hiba
```bash
# Ellenőrizd, hogy postgres egészséges-e
docker-compose logs postgres
```

---

**Készült:** 2026. június 13.
**Technológiák:** Docker, PostgreSQL, Apache Spark, Airflow, Superset, Prometheus, Grafana
**GitHub:** https://github.com/SZTAMAS02/iir-project
