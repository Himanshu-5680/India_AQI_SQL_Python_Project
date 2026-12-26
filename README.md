# India Air Quality Index (2015-2020) - End-to-End SQL & Python Analytics

![MySQL](https://img.shields.io/badge/Database-MySQL_8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.11+-3776AB?style=for-the-badge&logo=python&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite3-DB--API_%26_SQL_Magic-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![CI](https://github.com/Himanshu-5680/India_AQI_SQL_Python_Project/actions/workflows/ci_validation.yml/badge.svg)
![Status](https://img.shields.io/badge/Project_Status-In_Progress-2EA44F?style=for-the-badge)

> **From Raw CPCB Sensor Logs (76 MB) to Production Database Engineering & Visual Storytelling.**
> An end-to-end Data Analytics & Database Engineering portfolio project analyzing Indian Air Quality Data (2015-2020) using a Dual-Track **MySQL 8.0 + Python SQLite3** workflow inside VS Code.

---

## Project Architecture & Roadmap

<!-- ACHIEVEMENT-START -->
![Progress](https://img.shields.io/badge/Progress-50%25_Unlocked-2EA44F?style=for-the-badge) ![Rank](https://img.shields.io/badge/Rank-View_Builder-8250DF?style=for-the-badge)

**Milestone Tracker:** 🟩🟩🟩⬜⬜⬜ **(3/6 Phases Unlocked)**
<!-- ACHIEVEMENT-END -->

| Phase | Module / File | Core Capabilities Demonstrated | Status |
| :--- | :--- | :--- | :--- |
| **Phase 1-2** | `mysql_scripts/01_schema_and_load.sql` | Relational Schema, Constraints (`PK`, `FK`, `NOT NULL`), DDL & Bulk Load | 🏆 ![Achieved](https://img.shields.io/badge/ACHIEVED-Shipped-2EA44F?style=flat-square) |
| **Phase 3-4** | `mysql_scripts/02_cleaning_and_eda.sql` | `NULL` Audits, Sensor Anomaly Cleaning, Date Functions, Sub-queries, `GROUP BY` | 🏆 ![Achieved](https://img.shields.io/badge/ACHIEVED-Shipped-2EA44F?style=flat-square) |
| **Phase 5A** | `mysql_scripts/03_joins_and_views.sql` | Multi-Table `INNER` / `OUTER` / Anti-JOINs & Reporting `Views` | 🏆 ![Achieved](https://img.shields.io/badge/ACHIEVED-Shipped-2EA44F?style=flat-square) |
| **Phase 5B** | `mysql_scripts/04_stored_procedures.sql` | Parameterized `Stored Procedures` (`IN`/`OUT`) & Automated AQI Reporting | 🔥 ![Active](https://img.shields.io/badge/IN_PROGRESS-Active-D29922?style=flat-square) |
| **Phase 5C** | `mysql_scripts/05_acid_transactions.sql` | `ACID Transactions`, `SAVEPOINT`, `ROLLBACK` Recovery & Safe `COMMIT` | 🔒 ![Locked](https://img.shields.io/badge/LOCKED-Upcoming-6E7681?style=flat-square) |
| **Phase 6** | `notebooks/06_sqlite_python_analysis.ipynb` | Python `sqlite3` DB-API, `SQL Magic`, Metadata Inspection & Matplotlib Charts | 🔒 ![Locked](https://img.shields.io/badge/LOCKED-Upcoming-6E7681?style=flat-square) |

---

## Repository Structure

```text
India_AQI_SQL_Python_Project/
├── .github/workflows/ci_validation.yml   # Automated CI validation for SQL & Notebooks
├── data/                                 # Raw 76 MB CPCB CSVs (gitignored locally)
├── mysql_scripts/                        # Modular MySQL 8.0 engineering scripts
├── notebooks/                            # Python SQLite3 + SQL Magic analytics notebook
├── visuals/                              # Exported executive charts
└── README.md                             # Project documentation & business insights
```

---

## Key Business Objectives

- **Data Integrity & Sensor Auditing:** Identify inactive monitoring stations, missing AQI coverage, and sensor spikes before executive reporting.
- **Pollution Seasonality & Policy Impact:** Measure winter smog surges vs. monsoon dips and quantify the 2020 COVID-19 lockdown AQI drop across Indian states.
- **Production Readiness:** Abstract complex joins into reusable `Views`, automate city-level diagnostics via `Stored Procedures`, and enforce zero-loss bulk updates using `ACID Transactions`.
- **Python-Database Integration:** Demonstrate end-to-end programmatic database querying (`sqlite3` DB-API & Jupyter `SQL Magic`) feeding directly into executive visuals.
