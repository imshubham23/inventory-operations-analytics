-- Inventory Stock Level & Turnover Analysis using CTEs and Window Functions
WITH MonthlyStockSummary AS (
    SELECT
        warehouse_id,
        item_id,
        stock_level,
        units_sold,
        ROW_NUMBER() OVER (PARTITION BY warehouse_id ORDER BY units_sold DESC) as sales_rank
    FROM warehouse_inventory
    WHERE audit_date >= CURRENT_DATE - INTERVAL '30 days'
)
SELECT
    warehouse_id,
    item_id,
    stock_level,
    units_sold,
    sales_rank,
    CASE
        WHEN stock_level < (units_sold * 0.2) THEN 'Critical Reorder Needed'
        WHEN stock_level > (units_sold * 3.0) THEN 'Overstocked'
        ELSE 'Optimal'
    END AS inventory_health_status
FROM MonthlyStockSummary
WHERE sales_rank <= 10;
