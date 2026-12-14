-- Query 1: Manufacturer repair breakdown; warranty-covered vs paid subtypes
SELECT
    m.Name AS Manufacturer,
    COUNT(DISTINCT r.RepairID) AS TotalRepairs,
    SUM(CASE WHEN r.WarrantyID IS NOT NULL AND i.InspectionDate <= w.EndDate
             THEN 1 ELSE 0 END) AS CoveredWarrantySubtype,
    SUM(CASE WHEN r.WarrantyID IS NULL OR i.InspectionDate > w.EndDate
             THEN 1 ELSE 0 END) AS OutOfWarrantyPaidSubtype,
    COALESCE(SUM(rp.QuantityUsed * sp.UnitCost), 0.00) AS TotalPartsSpend,
    COALESCE(SUM(CASE WHEN r.WarrantyID IS NOT NULL AND i.InspectionDate <= w.EndDate
                      THEN rp.QuantityUsed * sp.UnitCost ELSE 0.00 END), 0.00)
        AS ManufacturerAbsorbedCost,
    COALESCE(SUM(CASE WHEN r.WarrantyID IS NULL OR i.InspectionDate > w.EndDate
                      THEN rp.QuantityUsed * sp.UnitCost ELSE 0.00 END), 0.00)
        AS CustomerBilledRevenue
FROM Manufacturer m
INNER JOIN Product p ON m.ManufacturerID = p.ManufacturerID
INNER JOIN Inspection i ON p.ProductID = i.ProductID
INNER JOIN Repair r ON i.InspectionID = r.InspectionID
LEFT JOIN Warranty w ON r.WarrantyID = w.WarrantyID
LEFT JOIN Repair_Part rp ON r.RepairID = rp.RepairID
LEFT JOIN Spare_Part sp ON rp.PartID = sp.PartID
GROUP BY m.ManufacturerID, m.Name
HAVING COUNT(DISTINCT r.RepairID) >= 1
ORDER BY TotalPartsSpend DESC;

-- Query 2: End-to-end traceability for repairs above mean parts cost
SELECT
    r.RepairID,
    c.FullName AS CustomerName,
    ret.RetailerName,
    ret.Branch AS RetailBranch,
    m.Name AS Manufacturer,
    p.Model AS ProductModel,
    p.SerialNo,
    i.ConditionStatus,
    t.FullName AS DiagnosingTechnician,
    sc.CentreName AS ServiceCentre,
    SUM(rp.QuantityUsed * sp.UnitCost) AS RepairPartsCost
FROM Repair r
INNER JOIN Inspection i ON r.InspectionID = i.InspectionID
INNER JOIN Technician t ON i.TechnicianID = t.TechnicianID
INNER JOIN Service_Centre sc ON r.CentreID = sc.CentreID
INNER JOIN Product p ON i.ProductID = p.ProductID
INNER JOIN Manufacturer m ON p.ManufacturerID = m.ManufacturerID
INNER JOIN Purchase pur ON p.ProductID = pur.ProductID
INNER JOIN Customer c ON pur.CustomerID = c.CustomerID
INNER JOIN Retailer ret ON pur.RetailerID = ret.RetailerID
INNER JOIN Repair_Part rp ON r.RepairID = rp.RepairID
INNER JOIN Spare_Part sp ON rp.PartID = sp.PartID
GROUP BY r.RepairID, c.FullName, ret.RetailerName, ret.Branch,
         m.Name, p.Model, p.SerialNo, i.ConditionStatus,
         t.FullName, sc.CentreName
HAVING SUM(rp.QuantityUsed * sp.UnitCost) > (
    SELECT AVG(RepairTotal)
    FROM (
        SELECT SUM(rp2.QuantityUsed * sp2.UnitCost) AS RepairTotal
        FROM Repair_Part rp2
        INNER JOIN Spare_Part sp2 ON rp2.PartID = sp2.PartID
        GROUP BY rp2.RepairID
    ) AS GlobalRepairAverages
)
ORDER BY RepairPartsCost DESC;

-- Query 3: Technician workload ranking and low-stock supplier alerts
WITH TechnicianWorkload AS (
    SELECT
        sc.CentreID,
        sc.CentreName,
        sc.City,
        t.TechnicianID,
        t.FullName AS TechnicianName,
        t.SkillSet,
        COUNT(i.InspectionID) AS TotalInspections,
        RANK() OVER (
            PARTITION BY sc.CentreID
            ORDER BY COUNT(i.InspectionID) DESC
        ) AS CentreWorkloadRank
    FROM Service_Centre sc
    INNER JOIN Technician t ON sc.CentreID = t.CentreID
    LEFT JOIN Inspection i ON t.TechnicianID = i.TechnicianID
    GROUP BY sc.CentreID, sc.CentreName, sc.City,
             t.TechnicianID, t.FullName, t.SkillSet
)
SELECT
    tw.CentreName,
    tw.City,
    tw.TechnicianName,
    tw.CentreWorkloadRank,
    r.RepairStatus,
    sp.PartName,
    sp.PartNumber,
    sp.StockQty AS CurrentStock,
    sup.SupplierName,
    sup.ContactPerson,
    sup.Email AS ReorderEmail
FROM TechnicianWorkload tw
LEFT JOIN Inspection i ON tw.TechnicianID = i.TechnicianID
LEFT JOIN Repair r ON i.InspectionID = r.InspectionID
LEFT JOIN Repair_Part rp ON r.RepairID = rp.RepairID
LEFT JOIN Spare_Part sp ON rp.PartID = sp.PartID
LEFT JOIN Supplier sup ON sp.SupplierID = sup.SupplierID
WHERE sp.StockQty < 15
ORDER BY sp.StockQty ASC, tw.CentreName;

-- Query optimisation: compare EXPLAIN before and after composite B-Tree index
EXPLAIN
SELECT RepairID, InspectionID, CentreID, RepairDate, RepairType, RepairStatus
FROM Repair
WHERE RepairStatus = 'Completed'
  AND RepairDate BETWEEN '2026-01-01' AND '2026-12-31';

CREATE INDEX idx_repair_status_date
    ON Repair (RepairStatus, RepairDate);

EXPLAIN
SELECT RepairID, InspectionID, CentreID, RepairDate, RepairType, RepairStatus
FROM Repair
WHERE RepairStatus = 'Completed'
  AND RepairDate BETWEEN '2026-01-01' AND '2026-12-31';
