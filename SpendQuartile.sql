WITH BaseData AS 
(
    SELECT 
        Campaign_ID,
        Channel_Used,
        Campaign_Goal,
        Date,
        Duration,
        Clicks,
        Impressions,
        Spend,
        CAST(REPLACE(Conversion_Rate, '%', '') AS FLOAT) / 100.0 AS Conversion_Rate_Cleaned,
        CAST(REPLACE(ROI, ',', '.') AS FLOAT) AS ROI_Cleaned -- Added to handle comma-separated decimals
    FROM ads_campaign
),
SpendQuartiles AS (
    SELECT 
        *,
        NTILE(4) OVER (ORDER BY Spend) AS Spend_Quartile, 
        (Clicks * Conversion_Rate_Cleaned / 100.0) AS Conversions,
        (Spend * ROI_Cleaned) AS Profit,
        (Clicks * 100.0 / Impressions) AS CTR
    FROM BaseData
)
SELECT 
    Spend_Quartile,
    COUNT(DISTINCT Campaign_ID) AS Campaign_Count,
    AVG(ROI_Cleaned) AS Avg_ROI,
    AVG(CTR) AS Avg_CTR,
    AVG(Profit) AS Avg_Profit,
    AVG(Spend) AS Avg_Spend
FROM SpendQuartiles
GROUP BY Spend_Quartile
ORDER BY Spend_Quartile;