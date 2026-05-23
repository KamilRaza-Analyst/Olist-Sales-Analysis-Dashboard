📊 Olist E-Commerce Sales & Logistics Analysis

📝 Project Overview

This project provides a comprehensive analysis of the Olist E-Commerce dataset, a large-scale Brazilian marketplace. The goal was to transform raw transactional data into actionable business intelligence to help stakeholders understand sales performance, customer behavior, and logistics efficiency.

I engineered an end-to-end pipeline—from SQL-based data transformation to interactive Power BI storytelling—to answer critical business questions regarding revenue growth and delivery performance.

🚀 Interactive Dashboard
<img width="1330" height="747" alt="Screenshot (9)" src="https://github.com/user-attachments/assets/b8cff3c4-f120-4ade-9eac-865929f7bd27" />



Key Features:

Executive KPIs: Real-time tracking of Total Revenue, Order Volume, and Average Order Value (AOV).

Logistics Tracking: Analysis of delivery lead times versus carrier estimates to identify regional bottlenecks.

Geographic Insights: Heatmaps showing revenue distribution across Brazilian states.

Temporal Trends: Hour-of-day and Month-over-Month (MoM) growth analysis.

🛠️ Tech Stack & Skills

SQL (PostgreSQL): Data extraction, complex joins, CTEs, and window functions for MoM growth.

Power BI: Data modeling, DAX (Data Analysis Expressions), and interactive visualization.

Data Cleaning: Handling null values, formatting timestamps, and mapping Portuguese categories to English.

📂 Data Engineering (The SQL "Engine")

While the dashboard provides the visuals, the core logic was built using professional-grade SQL queries. I focused on creating "clean" tables to reduce processing load within Power BI.

SQL Work-in-Progress

<img width="1011" height="692" alt="Screenshot (4)" src="https://github.com/user-attachments/assets/ced41d23-6e98-491d-a256-e154de978fd4" />
<img width="1205" height="641" alt="Screenshot (7)" src="https://github.com/user-attachments/assets/bc6c674b-ab6d-4ed4-ba31-ca5080cb2c1e" />

<img width="1018" height="805" alt="Screenshot (3)" src="https://github.com/user-attachments/assets/6518c3ea-d7c9-4c58-a447-ff10f25d8c37" />




Caption: Engineering Month-over-Month growth rates using Window Functions (LAG/OVER).

Technical Highlights:

Revenue Metrics: Built queries to calculate gross marketplace value excluding cancelled orders.

Logistics Logic: Used TIMESTAMP arithmetic to calculate actual vs. estimated delivery days.

Data Translation: Implemented COALESCE logic to ensure all product categories were mapped to English for international reporting.

📈 Key Business Insights

Peak Hours: Identified that the highest transaction volume occurs between 2:00 PM and 4:00 PM, suggesting optimal times for marketing pushes.

Growth Trends: Month-over-Month revenue showed a steady increase of X% during the late 2017 period.

Delivery Efficiency: While most orders arrive early, the state of [Insert State] showed consistent delays, indicating a need for a new fulfillment center.

📂 Repository Structure

olist_sales_analysis.sql: The full production-grade script used for data transformation.

Olist_Sales_Report.pbix: The Power BI source file.

Dashboard_Screenshots/: Folder containing visual previews of the analysis.

Data/: (Optional) Documentation on the dataset source.

👤 Contact & Connect

Kamil Raza

Email: kamilraza2006@gmail.com



