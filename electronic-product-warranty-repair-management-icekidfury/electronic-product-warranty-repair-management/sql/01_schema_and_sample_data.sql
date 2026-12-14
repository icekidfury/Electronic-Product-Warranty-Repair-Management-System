-- Electronic Product Warranty & Repair Management System
-- MySQL 8.0+
-- Source: Advanced Database Report.pdf (CMP7214)

DROP DATABASE IF EXISTS electronics_warranty_system;
CREATE DATABASE electronics_warranty_system;
USE electronics_warranty_system;

CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    Phone VARCHAR(25) NOT NULL,
    Address VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Retailer (
    RetailerID INT AUTO_INCREMENT PRIMARY KEY,
    RetailerName VARCHAR(100) NOT NULL,
    Branch VARCHAR(100) NOT NULL,
    ContactEmail VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Manufacturer (
    ManufacturerID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    ContactEmail VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Product (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    ManufacturerID INT NOT NULL,
    Model VARCHAR(100) NOT NULL,
    SerialNo VARCHAR(50) NOT NULL UNIQUE,
    Specifications TEXT,
    CONSTRAINT fk_product_manufacturer
        FOREIGN KEY (ManufacturerID) REFERENCES Manufacturer(ManufacturerID)
) ENGINE=InnoDB;

CREATE TABLE Purchase (
    PurchaseID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    RetailerID INT NOT NULL,
    ProductID INT NOT NULL,
    PurchaseDate DATE NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL CHECK (TotalAmount > 0),
    ReceiptNo VARCHAR(50) NOT NULL UNIQUE,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (RetailerID) REFERENCES Retailer(RetailerID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
) ENGINE=InnoDB;

CREATE TABLE Warranty (
    WarrantyID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT NOT NULL,
    WarrantyType VARCHAR(50) NOT NULL,
    Coverage VARCHAR(255) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    CONSTRAINT chk_warranty_dates CHECK (EndDate > StartDate),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Service_Centre (
    CentreID INT AUTO_INCREMENT PRIMARY KEY,
    CentreName VARCHAR(100) NOT NULL,
    Address VARCHAR(255) NOT NULL,
    City VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Technician (
    TechnicianID INT AUTO_INCREMENT PRIMARY KEY,
    CentreID INT NOT NULL,
    FullName VARCHAR(100) NOT NULL,
    SkillSet VARCHAR(150) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    FOREIGN KEY (CentreID) REFERENCES Service_Centre(CentreID)
) ENGINE=InnoDB;

CREATE TABLE Inspection (
    InspectionID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT NOT NULL,
    TechnicianID INT NOT NULL,
    InspectionDate DATE NOT NULL,
    FaultDescription TEXT NOT NULL,
    ConditionStatus VARCHAR(50) NOT NULL,
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID),
    FOREIGN KEY (TechnicianID) REFERENCES Technician(TechnicianID)
) ENGINE=InnoDB;

CREATE TABLE Repair (
    RepairID INT AUTO_INCREMENT PRIMARY KEY,
    InspectionID INT NOT NULL,
    WarrantyID INT NULL,
    CentreID INT NOT NULL,
    RepairDate DATE NOT NULL,
    RepairType VARCHAR(50) NOT NULL,
    RepairStatus VARCHAR(50) NOT NULL
        CHECK (RepairStatus IN ('Pending','In Progress','Completed','Cancelled')),
    Notes TEXT,
    FOREIGN KEY (InspectionID) REFERENCES Inspection(InspectionID),
    FOREIGN KEY (WarrantyID) REFERENCES Warranty(WarrantyID),
    FOREIGN KEY (CentreID) REFERENCES Service_Centre(CentreID)
) ENGINE=InnoDB;

CREATE TABLE Supplier (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL,
    ContactPerson VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Spare_Part (
    PartID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierID INT NOT NULL,
    PartName VARCHAR(100) NOT NULL,
    PartNumber VARCHAR(50) NOT NULL UNIQUE,
    UnitCost DECIMAL(10,2) NOT NULL CHECK (UnitCost > 0),
    StockQty INT NOT NULL DEFAULT 0 CHECK (StockQty >= 0),
    FOREIGN KEY (SupplierID) REFERENCES Supplier(SupplierID)
) ENGINE=InnoDB;

CREATE TABLE Repair_Part (
    RepairID INT NOT NULL,
    PartID INT NOT NULL,
    QuantityUsed INT NOT NULL DEFAULT 1 CHECK (QuantityUsed > 0),
    PRIMARY KEY (RepairID, PartID),
    FOREIGN KEY (RepairID) REFERENCES Repair(RepairID) ON DELETE CASCADE,
    FOREIGN KEY (PartID) REFERENCES Spare_Part(PartID)
) ENGINE=InnoDB;

-- Sample data from the report's SQL listings
INSERT INTO Customer (FullName, Email, Phone, Address) VALUES
('Aarav Patel','aarav.patel@email.co.uk','07700900111','14 Broad Street, Birmingham, B1 2HF'),
('Sophie Williams','sophie.w@email.co.uk','07700900222','88 Edgbaston Park Rd, Birmingham, B15 2TT'),
('Liam O''Connor','liam.oconnor@email.co.uk','07700900333','22 Moseley High St, Birmingham, B13 8JL'),
('Fatima Khan','fatima.khan@email.co.uk','07700900444','5 Soho Hill, Handsworth, B19 1AA'),
('Oliver Bennett','oliver.b@email.co.uk','07700900555','102 Digbeth High St, Birmingham, B5 6DY');

INSERT INTO Retailer (RetailerName, Branch, ContactEmail, Phone) VALUES
('Currys','Birmingham Bullring','bullring@currys.co.uk','03445610001'),
('John Lewis','Solihull Touchwood','solihull@johnlewis.co.uk','01217041121'),
('Argos','Dudley Merry Hill','merryhill@argos.co.uk','03456402020'),
('Amazon UK','Online Fulfilment','support@amazon.co.uk','08002797234');

INSERT INTO Manufacturer (Name, ContactEmail, Phone) VALUES
('Dell Technologies','warranty.uk@dell.com','08000282660'),
('Apple Inc.','service.uk@apple.com','08001076285'),
('Samsung Electronics','support@samsung.co.uk','03330000333'),
('Sony UK','repairs@sony.co.uk','02073652810');

INSERT INTO Product (ManufacturerID, Model, SerialNo, Specifications) VALUES
(1,'XPS 15 9530','SN-DELL-9530-01','Intel i7, 16 GB RAM, 1 TB SSD, OLED'),
(2,'MacBook Pro 14 M3','SN-APPL-MBP-02','Apple M3 Pro, 18 GB RAM, 512 GB SSD'),
(3,'Galaxy S24 Ultra','SN-SAMS-S24-03','256 GB Titanium Gray, 6.8-inch AMOLED'),
(4,'Bravia XR A80L 55"','SN-SONY-TV-04','55-inch 4K HDR OLED Smart TV'),
(1,'Alienware m16','SN-DELL-AW-05','AMD Ryzen 9, 32 GB RAM, RTX 4080');

INSERT INTO Purchase (CustomerID, RetailerID, ProductID, PurchaseDate, TotalAmount, ReceiptNo) VALUES
(1,1,1,'2025-02-10',1899.99,'REC-2025-1001'),
(2,2,2,'2025-04-15',2099.00,'REC-2025-1002'),
(3,4,3,'2025-06-20',1249.00,'REC-2025-1003'),
(4,3,4,'2024-05-01',1599.00,'REC-2024-1004'),
(5,1,5,'2025-09-12',2299.50,'REC-2025-1005');

INSERT INTO Warranty (ProductID, WarrantyType, Coverage, StartDate, EndDate) VALUES
(1,'Extended Care','Parts, Labour & Accidental Damage','2025-02-10','2028-02-10'),
(2,'AppleCare+','Hardware & Battery Service','2025-04-15','2028-04-15'),
(3,'Standard Manufacturer','Hardware Defects Only','2025-06-20','2027-06-20'),
(4,'Standard Manufacturer','Parts & Labour','2024-05-01','2025-05-01'),
(5,'Premium Support','On-site Parts & Labour','2025-09-12','2027-09-12');

INSERT INTO Service_Centre (CentreName, Address, City) VALUES
('West Midlands Repair Hub','105 Aston Expressway','Birmingham'),
('Black Country Tech Centre','12 Waterfront Way','Dudley'),
('Coventry Diagnostics Lab','88 Ringway South','Coventry');

INSERT INTO Technician (CentreID, FullName, SkillSet, Phone) VALUES
(1,'Marcus Vance','Laptop Motherboards & Thermal Systems','07800111222'),
(1,'Priya Nair','OLED Panels & Power Boards','07800333444'),
(2,'Callum Reid','Smartphones & Micro-Soldering','07800555666'),
(3,'Elena Rostova','Apple Logic Boards & Displays','07800777888');

INSERT INTO Inspection (ProductID, TechnicianID, InspectionDate, FaultDescription, ConditionStatus) VALUES
(1,1,'2026-01-12','Battery swelling and thermal throttling under load','Fair - Minor Case Bulge'),
(3,3,'2026-02-18','Vertical green line across AMOLED screen','Good - No Physical Drops'),
(4,2,'2026-03-05','TV fails to power on, clicking relay sound','Good - Wall Mounted'),
(2,4,'2026-04-10','USB-C Thunderbolt port not recognizing external display','Excellent');

INSERT INTO Repair (InspectionID, WarrantyID, CentreID, RepairDate, RepairType, RepairStatus, Notes) VALUES
(1,1,1,'2026-01-15','Warranty Replacement','Completed','Replaced swollen battery and cleaned heatsink'),
(2,3,2,'2026-02-20','Warranty Screen Swap','Completed','Installed new OEM display module'),
(3,NULL,1,'2026-03-08','Out-of-Warranty Paid','Completed','Customer approved paid power board replacement'),
(4,2,3,'2026-04-12','Warranty Port Repair','In Progress','Awaiting I/O daughterboard delivery');

INSERT INTO Supplier (SupplierName, ContactPerson, Phone, Email) VALUES
('EuroParts Electronics Ltd','David Miller','01214445566','orders@europarts.co.uk'),
('UK Mobile Spares Direct','Sarah Jenkins','01384777888','sales@ukmobilespares.co.uk'),
('Global Display Components','Kenji Tanaka','02089990011','supply@globaldisplays.com');

INSERT INTO Spare_Part (SupplierID, PartName, PartNumber, UnitCost, StockQty) VALUES
(1,'Dell 86 Wh Lithium Battery','PN-DL-86WH',85.00,18),
(1,'XPS Dual-Fan Heatsink','PN-DL-HS95',42.50,12),
(2,'S24 Ultra AMOLED Assembly','PN-SM-S24D',195.00,9),
(3,'Sony A80L Power Supply Unit','PN-SN-PSU55',140.00,6),
(1,'MacBook M3 USB-C I/O Board','PN-AP-USBC',65.00,15);

INSERT INTO Repair_Part (RepairID, PartID, QuantityUsed) VALUES
(1,1,1),(1,2,1),(2,3,1),(3,4,1),(4,5,1);
