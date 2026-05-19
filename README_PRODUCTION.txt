================================================================================
                PRODUCTION DEPLOYMENT CHECKLIST
================================================================================

✅ COMPLETED ITEMS:

1. Data Ingestion
   ✓ CBK dataset loaded (120,000 agents)
   ✓ Geospatial indexing enabled
   ✓ Idempotent upsert logic
   ✓ Unit tests passing

2. Database
   ✓ PostGIS configured (PostgreSQL 15.3 + PostGIS 3.3)
   ✓ Spatial indexes created
   ✓ Connection tested & verified

3. Analytics
   ✓ Grid-based density heatmaps (0.01° resolution)
   ✓ Ward aggregates materialized
   ✓ Optimal placement recommendations

4. Visualization
   ✓ Kepler.gl dashboard (3 layers: agents, wards, grid)
   ✓ GeoJSON exports ready (agents.geojson, wards.geojson, grid.geojson)
   ✓ Documentation complete

5. DevOps
   ✓ docker-compose.yml configured
   ✓ Airflow DAG template created
   ✓ Makefile with standard commands
   ✓ .env.sample provided
   ✓ Git history clean and committed

================================================================================
                        DEPLOYMENT STEPS
================================================================================

STEP 1: Clone Repository
  $ git clone <repo-url>
  $ cd Agent_Network_Analytics
  $ git checkout main

STEP 2: Install Dependencies
  $ pip install -r requirements.txt

STEP 3: Configure Environment
  $ cp .env.sample .env
  $ # Edit .env with your PostGIS credentials
  $ cat .env
  # MPESA_DATABASE_URL=postgresql://mpesa:mpesa_pass@localhost:5433/mpesa

STEP 4: Start Database (Docker)
  $ docker compose up -d postgis
  $ sleep 10  # Wait for PostGIS to initialize
  $ docker ps | grep postgis

STEP 5: Run Ingestion Pipeline
  $ python3 ingestion/cbk_loader.py
  $ python3 scripts/create_ward_aggregates.py
  $ python3 spatial/ward_analysis.py

STEP 6: Export & Verify
  $ python3 scripts/export_for_kepler.py
  $ ls -lh data/kepler/*.geojson

STEP 7: Run Tests
  $ pytest tests/ -v

STEP 8: Deploy Visualization
  Option A (Cloud): Upload GeoJSON files to https://kepler.gl
  Option B (Local): Open maps/kepler_viewer.html in browser
  Option C (Web): Deploy maps/kepler_viewer.html to web server

STEP 9: Optional—Schedule with Airflow
  $ export AIRFLOW_HOME=/opt/airflow
  $ airflow webserver -p 8080 &
  $ airflow scheduler &
  # Copy dags/ingest_cbk_dag.py to $AIRFLOW_HOME/dags/
  # Trigger: airflow dags trigger ingest_cbk

================================================================================
                        PRODUCTION NOTES
================================================================================

Database:
  - Connection: postgresql://mpesa:mpesa_pass@localhost:5433/mpesa
  - Tables: agents, wards, agent_density_grid, ward_agent_aggregates
  - Indexes: All geometry columns indexed (GIST)
  - Backup: Enable PostgreSQL backups daily

GeoJSON Files:
  - agents.geojson: 120k points, ~3.2 MB (update daily if data changes)
  - wards.geojson: 879 polygons, ~0.6 MB (static until ward data updates)
  - grid.geojson: 10k+ cells, ~1.2 MB (regenerate with new cell size as needed)

Monitoring:
  - Check data freshness: SELECT MAX(created_at) FROM agents;
  - Validate geometry: SELECT COUNT(*) FROM agents WHERE geom IS NULL;
  - Monitor disk: df -h /var/lib/postgresql/
  - Monitor connections: SELECT count(*) FROM pg_stat_activity;

Scaling:
  - For >1M agents: Use partitioning or separate tables per region
  - For real-time: Stream data via Kafka/Kinesis instead of batch
  - For web: Deploy Kepler.gl to CDN, use geojson.io for preview

================================================================================
                          SUPPORT & DOCS
================================================================================

Documentation:
  - docs/README.md ........... Project overview
  - docs/SETUP.md ............ Installation guide
  - docs/KEPLER_SETUP.md ..... Visualization guide
  - docs/PROJECT_SUMMARY.md .. Full project report

Quick Commands:
  make install ............ Install dependencies
  make run-ingest ......... Run ingestion
  make run-ward-analysis .. Run ward analysis
  make lint ............... Run tests

Contact:
  - GitHub Issues: <repo-url>/issues
  - Slack: #data-engineering
  - Email: data-team@company.com

================================================================================
                   DEPLOYMENT COMPLETE ✓
================================================================================
