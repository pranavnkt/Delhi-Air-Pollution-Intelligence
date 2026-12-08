# Delhi Air Pollution Intelligence | 2025

An end-to-end data analytics project analysing hourly PM2.5 pollution across Delhi's air quality monitoring stations during 2025.

The project uses **Python, MySQL and Tableau** to transform raw air quality readings into analytical datasets, investigate pollution patterns and present findings through interactive dashboards.

## Project Overview

Air pollution varies significantly across locations, seasons and time periods. This project investigates these variations using hourly PM2.5 readings from Delhi's monitoring network.

### Objectives

- Analyse daily, monthly and seasonal PM2.5 patterns across Delhi.
- Compare annual pollution levels across monitoring stations.
- Examine differences between winter and monsoon pollution.
- Identify unusually high pollution days using a statistical threshold.
- Evaluate monitoring station data coverage.
- Present the findings through interactive Tableau dashboards.

## Technology Stack

| Tool | Purpose |
|---|---|
| Python | Data inspection, cleaning and preparation |
| Pandas, NumPy | Data manipulation and analysis |
| Matplotlib, Seaborn | Exploratory data analysis |
| MySQL | Data storage and analytical SQL queries |
| Tableau Public | Interactive visualisation and dashboards |
| VS Code, Jupyter Notebook | Development environment |

## Dataset

- **Geographic coverage:** Delhi, India
- **Period:** 1 January – 31 December 2025
- **Frequency:** Hourly
- **Primary pollutant:** PM2.5
- **Monitoring stations selected:** 35
- **Expected hourly observations:** 8,760 per station
- **Total station-level records:** 306,600

The project uses CPCB/CAAQMS air quality monitoring data distributed through the India Air Quality Portal.

PM2.5 measurements are expressed in µg/m³.

## Project Workflow

### 1. Python — Data Preparation and Exploration

- Inspected the raw dataset and its structure.
- Examined missing values and station-level data completeness.
- Selected 35 monitoring stations with at least 90% data completeness.
- Prepared city-level and station-level datasets.
- Converted station observations into a long-format analytical dataset.
- Conducted exploratory analysis of pollution trends and distributions.

### 2. MySQL — Data Analysis

Loaded the prepared datasets into MySQL and performed analytical queries covering:

- Data validation and completeness.
- City-wide hourly, daily and monthly averages.
- Seasonal pollution comparisons.
- Weekday versus weekend patterns.
- Monitoring station annual averages and data coverage.
- Month-over-month changes using `LAG()`.
- Cumulative averages and window functions.
- Station rankings using ranking functions.
- Station-level monthly and seasonal comparisons.
- Unusually high pollution days.
- Winter versus monsoon station-level differences.

### 3. Tableau — Interactive Dashboards

Four dashboards were developed to communicate the analytical findings.

**Dashboard 1 — Executive Overview**

City-wide pollution KPIs, monthly and daily PM2.5 trends, and key findings.

**Dashboard 2 — Monitoring Station Intelligence**

Annual PM2.5 comparison and monitoring station data coverage.

**Dashboard 3 — Station-Level Pollution Patterns**

Station-level monthly heatmap and geographical distribution of monitoring stations.

**Dashboard 4 — Seasonal & Pollution Spike Analysis**

Seasonal comparisons, unusually high pollution days and winter versus monsoon station-level analysis.

## Dashboard Previews

### 1. Executive Overview

![Executive Overview](images/01_executive_overview.png)

### 2. Monitoring Station Intelligence

![Monitoring Station Intelligence](images/02_station_intelligence.png)

### 3. Station-Level Pollution Patterns

![Station-Level Pollution Patterns](images/03_station_patterns.png)

### 4. Seasonal & Pollution Spike Analysis

![Seasonal & Pollution Spike Analysis](images/04_seasonal_spike_analysis.png)


**Explore the published Tableau project:**

https://public.tableau.com/views/DelhiAirPollutionIntelligence/01ExecutiveOverview

## Key Findings

### City-wide Analysis

| Metric | Result |
|---|---:|
| Annual average PM2.5 | 96.54 µg/m³ |
| Highest daily average | 389.82 µg/m³ |
| Lowest daily average | 14.49 µg/m³ |
| Monitoring stations analysed | 35 |
| Unusually high pollution days | 23 |

### Monthly Pollution Patterns

- November recorded the highest monthly average: **215.28 µg/m³**.
- July recorded the lowest monthly average: **29.15 µg/m³**.

### Seasonal Pollution Patterns

City-wide seasonal averages:

| Season | Average PM2.5 (µg/m³) |
|---|---:|
| Winter | 173.86 |
| Summer | 71.25 |
| Monsoon | 36.34 |
| Post-monsoon | 109.21 |

Winter's average was approximately 4.8 times the monsoon average.

Season definitions used in this analysis:

- Winter: November, December, January and February.
- Summer: March, April and May.
- Monsoon: June, July, August and September.
- Post-monsoon: October.

### Monitoring Station Analysis

- Jahangirpuri recorded the highest annual station average at **129.50 µg/m³**.
- NSIT Dwarka recorded the lowest annual station average at **73.72 µg/m³**.
- Wazirpur appeared among the five highest-pollution stations in 11 months.

These are observations from the selected monitoring stations, not official declarations of pollution hotspots.

### Unusually High Pollution Days

A statistical threshold of mean daily PM2.5 plus two standard deviations was used to identify unusually high days.

This identified 23 days. The threshold is an analytical anomaly-detection method, not an official health or regulatory threshold.

## Data Quality and Limitations

- The station-level dataset contains 306,600 expected hourly records.
- There are 11,947 missing PM2.5 readings.
- No missing readings are assumed to represent zero pollution.
- Station selection was based on at least 90% data completeness.
- Station comparisons reflect the selected monitoring network and the 2025 observation period.
- Statistical associations and seasonal differences do not establish causation.

## Repository Structure

```text
Delhi-Air-Pollution-Intelligence/
│
├── data/
│   ├── raw/
│   ├── processed/
│   └── sql_exports/
│
├── docs/
├── notebooks/
│   └── 01_project_setup_clean.ipynb
│
├── sql/
├── tableau/
├── README.md
└── .gitignore
```

## Project Purpose

This project demonstrates an end-to-end data analytics workflow involving data preparation, exploratory analysis, SQL-based business-style investigation and interactive visualisation.

It focuses on converting raw environmental data into structured, interpretable insights that can support further investigation and informed decision-making.

---

**Tools:** Python | MySQL | Tableau Public