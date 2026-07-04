# 🏏 WTC 2023-2025: Ultimate Playing XI Analytics

## 📋 Project Overview
This project is an end-to-end sports analytics pipeline. The objective was to mathematically derive the ultimate World Test Championship (WTC) Playing XI using raw match data. It features a complete ETL workflow: web scraping with Python, relational data warehousing in PostgreSQL, and dynamic visualization in Power BI.

## 📑 Analytics & Engineering Presentation
For a deep dive into the Python scraping methodology, the SQL architecture, and the DAX mathematics used to select the team, view the presentation here: 
**[👉 Click here to view the Project Presentation](WTC_Analytics_Presentation.pdf)**

## ⚙️ Data Engineering Architecture
* **Extract (Python):** Scraped and parsed raw match data from 30 WTC fixtures via ESPN Cricinfo using BeautifulSoup.
* **Transform (PostgreSQL):** Engineered a Star Schema database. Built optimized `VIEWS` to pre-aggregate batting, bowling, and wicket-keeping metrics to optimize BI performance.
* **Load (Power BI):** Designed a broadcast-quality dashboard utilizing Top N filtering, cross-filtering slicers, and dynamic KPI tracking.

## 🧠 The "True All-Rounder" Algorithm
To prevent pure batters or pure bowlers from skewing the All-Rounder selection, a composite DAX multiplier was created:
`True_AR_Score = Total_Runs × Total_Wickets`
This mathematically penalized part-timers and successfully isolated Ravindra Jadeja as the statistically optimal selection.

## 🖼️ The Broadcast-Ready Dashboard
![WTC Dashboard](wtc_dashboard.png)

## 📂 Files in this Repository
* `wtc_2025.pbix`: The interactive Power BI dashboard.
* `wtc_database_architecture.sql`: The PostgreSQL database architecture and View creation scripts.
* `test_clean.ipynb` & `test_2025_raw.ipynb`: The Python data extraction and cleaning scripts.
* `WTC_Analytics_Presentation.pdf`: The final business presentation.
