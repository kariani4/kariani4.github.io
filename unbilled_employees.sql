USE grant_tracker;

WITH hours_per_person AS (
    SELECT employee_id, SUM(hours) AS total_hours
    FROM training_hours
    GROUP BY employee_id
)
SELECT e.employee_id,
       e.job_title,
       e.training_completed,
       LEAST(h.total_hours, 200) AS claimable_hours,
       LEAST(h.total_hours, 200) * 26 AS unbilled_amount
FROM employees e
JOIN hours_per_person h ON h.employee_id = e.employee_id
LEFT JOIN invoices i ON i.employee_id = e.employee_id
WHERE i.invoice_id IS NULL
  AND DATE_ADD(e.training_completed, INTERVAL 90 DAY) <= '2026-12-27'
  AND (e.separation_date IS NULL
       OR e.separation_date >= DATE_ADD(e.training_completed, INTERVAL 90 DAY))
ORDER BY unbilled_amount DESC;