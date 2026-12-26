CREATE DATABASE Airline_Analysis;
USE Airline_Analysis;

SELECT * FROM Airline_Analysis_Table;
SELECT COUNT(*) AS Total_Flights FROM Airline_Analysis_Table;
SELECT TOP 10 * FROM Airline_Analysis_Table;

-- Q: Verify missing delay values after CSV import
SELECT
    COUNT(*) AS Total_Flights,
    SUM(CASE WHEN departure_delay_min IS NULL THEN 1 ELSE 0 END)
        AS Missing_Departure_Delay,
    SUM(CASE WHEN arrival_delay_min IS NULL THEN 1 ELSE 0 END)
        AS Missing_Arrival_Delay
FROM Airline_Analysis_Table;

-- KPI ANALYSIS
-- Q: Calculate overall flight KPIs
SELECT
    COUNT(*) AS Total_Flights,
    SUM(CASE
        WHEN flight_status = 'Completed' THEN 1
        ELSE 0
    END) AS Completed_Flights,
        SUM(CASE
        WHEN flight_status = 'Cancelled' THEN 1
        ELSE 0
    END) AS Cancelled_Flights,
        SUM(CASE
        WHEN flight_status = 'Diverted' THEN 1
        ELSE 0
    END) AS Diverted_Flights
FROM Airline_Analysis_Table;

-- Q: Calculate average departure and arrival delays
SELECT
    AVG(departure_delay_min) AS Avg_Departure_Delay,
    AVG(arrival_delay_min) AS Avg_Arrival_Delay
FROM Airline_Analysis_Table;

-- Q: Calculate total flights by flight status and percentage distribution of each flight status
SELECT
    flight_status,
    COUNT(*) AS Total_Flights,
    CAST(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM Airline_Analysis_Table)
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Airline_Analysis_Table 
GROUP BY flight_status;

-- Q: Calculate overall flight cancellation rate
SELECT
    COUNT(*) AS Total_Flights,
    SUM(CASE
        WHEN flight_status = 'Cancelled' THEN 1
        ELSE 0
    END) AS Cancelled_Flights,
    CAST(
        SUM(CASE
            WHEN flight_status = 'Cancelled' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Cancellation_Rate_Percentage
FROM Airline_Analysis_Table;

-- MONTHLY FLIGHT ANALYSIS
-- Q: Calculate total flights for each month
SELECT
    YEAR(flight_date) AS Flight_Year,
    MONTH(flight_date) AS Flight_Month,
    COUNT(*) AS Total_Flights
FROM Airline_Analysis_Table
GROUP BY
    YEAR(flight_date),
    MONTH(flight_date)
ORDER BY
    Flight_Year,
    Flight_Month;

-- Q: Calculate monthly average departure and arrival delays
SELECT
    MONTH(flight_date) AS Flight_Month,
    AVG(departure_delay_min) AS Avg_Departure_Delay,
    AVG(arrival_delay_min) AS Avg_Arrival_Delay
FROM Airline_Analysis_Table
GROUP BY MONTH(flight_date)
ORDER BY Flight_Month;

-- Q: Calculate monthly cancelled flights
SELECT
    MONTH(flight_date) AS Flight_Month,
    COUNT(*) AS Cancelled_Flights
FROM Airline_Analysis_Table
WHERE flight_status = 'Cancelled'
GROUP BY MONTH(flight_date)
ORDER BY Flight_Month;

-- AIRLINE PERFORMANCE ANALYSIS
-- Q: Calculate average delays for each airline
SELECT
    airline,
    AVG(departure_delay_min) AS Avg_Departure_Delay,
    AVG(arrival_delay_min) AS Avg_Arrival_Delay
FROM Airline_Analysis_Table
GROUP BY airline
ORDER BY Avg_Arrival_Delay DESC;

-- Q: Calculate cancellation count and rate for each airline
SELECT
    airline,
    COUNT(*) AS Total_Flights,
    SUM(CASE
        WHEN flight_status = 'Cancelled' THEN 1
        ELSE 0
    END) AS Cancelled_Flights,
    CAST(
        SUM(CASE
            WHEN flight_status = 'Cancelled' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Cancellation_Rate
FROM Airline_Analysis_Table
GROUP BY airline
ORDER BY Cancellation_Rate DESC;

-- Q: Compare completed, cancelled and diverted flights for each airline
SELECT
    airline,
    SUM(CASE WHEN flight_status = 'Completed'
        THEN 1 ELSE 0 END) AS Completed_Flights,
    SUM(CASE WHEN flight_status = 'Cancelled'
        THEN 1 ELSE 0 END) AS Cancelled_Flights,
    SUM(CASE WHEN flight_status = 'Diverted'
        THEN 1 ELSE 0 END) AS Diverted_Flights
FROM Airline_Analysis_Table
GROUP BY airline
ORDER BY airline;

-- ROUTE PERFORMANCE ANALYSIS
-- Q: Calculate average delays for each route
SELECT
    route,
    AVG(departure_delay_min) AS Avg_Departure_Delay,
    AVG(arrival_delay_min) AS Avg_Arrival_Delay
FROM Airline_Analysis_Table
GROUP BY route
ORDER BY Avg_Arrival_Delay DESC;

-- Q: Identify top 10 routes with highest average arrival delays

SELECT TOP 10
    route,
    AVG(arrival_delay_min) AS Avg_Arrival_Delay
FROM Airline_Analysis_Table
GROUP BY route
ORDER BY Avg_Arrival_Delay DESC;

-- Q: Identify routes with highest flight volume
SELECT
    route,
    COUNT(*) AS Total_Flights
FROM Airline_Analysis_Table
GROUP BY route
ORDER BY Total_Flights DESC;

-- PASSENGER IMPACT ANALYSIS
-- Q: Calculate overall passenger impact metrics

SELECT
    SUM(passengers_affected) AS Total_Passengers_Affected,
    AVG(CAST(passengers_affected AS FLOAT))
        AS Avg_Passengers_Affected,
    MIN(passengers_affected) AS Minimum_Value,
    MAX(passengers_affected) AS Maximum_Value
FROM Airline_Analysis_Table;

-- Q: Analyze passenger impact for each airline
SELECT
    airline,
    SUM(passengers_affected) AS Total_Passengers_Affected,
    AVG(CAST(passengers_affected AS FLOAT))
        AS Avg_Passengers_Affected
FROM Airline_Analysis_Table
GROUP BY airline
ORDER BY Total_Passengers_Affected DESC;

-- Subquery: Flights with Above-Average Arrival Delay
SELECT
    flight_id,
    airline,
    route,
    arrival_delay_min
FROM Airline_Analysis_Table
WHERE arrival_delay_min >
(
    SELECT AVG(arrival_delay_min)
    FROM Airline_Analysis_Table
    )
ORDER BY arrival_delay_min DESC;

-- CTE: Airline Delay Analysis
WITH AirlineSummary AS
(
    SELECT
        airline,
        AVG(departure_delay_min) AS Avg_Departure_Delay,
        AVG(arrival_delay_min) AS Avg_Arrival_Delay
    FROM Airline_Analysis_Table
    GROUP BY airline
)
-- Window Function: Rank Airlines by Arrival Delay
SELECT *
FROM AirlineSummary
ORDER BY Avg_Arrival_Delay DESC;
SELECT
    airline,
    AVG(arrival_delay_min) AS Avg_Arrival_Delay,
    RANK() OVER (
        ORDER BY AVG(arrival_delay_min) DESC
    ) AS Airline_Rank
FROM Airline_Analysis_Table GROUP BY airline;

-- Window Function: Running Monthly Flight Count
WITH MonthlyFlights AS
(
    SELECT
        MONTH(flight_date) AS Flight_Month,
        COUNT(*) AS Total_Flights
    FROM Airline_Analysis_Table
    GROUP BY MONTH(flight_date))
SELECT
    Flight_Month,
    Total_Flights,
    SUM(Total_Flights) OVER (
        ORDER BY Flight_Month
    ) AS Running_Total
FROM MonthlyFlights
ORDER BY Flight_Month;