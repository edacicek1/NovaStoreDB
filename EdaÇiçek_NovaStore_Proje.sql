CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

-- Categories
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName VARCHAR(50) NOT NULL
);

-- Customers
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    FullName VARCHAR(50) NOT NULL,
    City VARCHAR(20),
    Email VARCHAR(100) UNIQUE
);

-- Products
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2),
    Stock INT DEFAULT 0,
    CategoryID INT,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

-- Orders
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    CustomerID INT,
    OrderDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- OrderDetails
CREATE TABLE OrderDetails (
    DetailID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT,
    ProductID INT,
    Quantity INT,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- KATEGORÝLER

INSERT INTO Categories (CategoryName)
VALUES
('Elektronik'),
('Giyim'),
('Kitap'),
('Kozmetik'),
('Ev ve Yaþam');

-- ÜRÜNLER

INSERT INTO Products (ProductName, Price, Stock, CategoryID)
VALUES
('Akýllý Telefon',25000,15,1),
('Laptop',42000,8,1),
('Bluetooth Kulaklýk',1800,35,1),

('Erkek Tiþört',450,50,2),
('Kadýn Mont',2200,12,2),
('Spor Ayakkabý',3200,18,2),

('SQL Eðitim Kitabý',350,25,3),
('Roman Kitabý',180,40,3),

('Parfüm',1500,10,4),
('Nemlendirici Krem',650,22,4),

('Masa Lambasý',900,16,5),
('Kahve Makinesi',4800,7,5);

-- MÜÞTERÝLER

INSERT INTO Customers (FullName, City, Email)
VALUES
('Ahmet Yýlmaz','Ýstanbul','ahmet@mail.com'),
('Ayþe Demir','Ankara','ayse@mail.com'),
('Mehmet Kaya','Ýzmir','mehmet@mail.com'),
('Zeynep Çelik','Bursa','zeynep@mail.com'),
('Elif Þahin','Antalya','elif@mail.com'),
('Can Arslan','Eskiþehir','can@mail.com');

-- SÝPARÝÞLER

INSERT INTO Orders (CustomerID, OrderDate, TotalAmount)
VALUES
(1,'2026-05-01',25350),
(2,'2026-05-03',3650),
(3,'2026-05-05',530),
(4,'2026-05-10',6300),
(5,'2026-05-12',2450),
(6,'2026-05-15',4800),
(1,'2026-05-20',1800),
(2,'2026-05-25',900),
(3,'2026-06-01',2200),
(4,'2026-06-05',42000);

-- SÝPARÝÞ DETAYLARI

INSERT INTO OrderDetails (OrderID, ProductID, Quantity)
VALUES
(1,1,1),
(1,7,1),

(2,6,1),
(2,4,1),

(3,7,1),
(3,8,1),

(4,9,1),
(4,12,1),

(5,5,1),
(5,10,1),

(6,12,1),

(7,3,1),

(8,11,1),

(9,5,1),

(10,2,1);

-- Soru 1
-- Stok miktarý 20'den az olan ürünler

SELECT ProductName, Stock
FROM Products
WHERE Stock < 20
ORDER BY Stock DESC;

-- Soru 2
-- Hangi müþteri hangi tarihte sipariþ vermiþ?

SELECT
    c.FullName AS MusteriAdi,
    c.City AS Sehir,
    o.OrderDate AS SiparisTarihi,
    o.TotalAmount AS ToplamTutar
FROM Customers c
INNER JOIN Orders o
ON c.CustomerID = o.CustomerID;

-- Soru 3
-- Ahmet Yýlmaz'ýn aldýðý ürünlerin isimleri, fiyatlarý ve kategorileri

SELECT
    c.FullName AS MusteriAdi,
    p.ProductName AS UrunAdi,
    p.Price AS Fiyat,
    cat.CategoryName AS Kategori
FROM Customers c
INNER JOIN Orders o
    ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od
    ON o.OrderID = od.OrderID
INNER JOIN Products p
    ON od.ProductID = p.ProductID
INNER JOIN Categories cat
    ON p.CategoryID = cat.CategoryID
WHERE c.FullName = 'Ahmet Yýlmaz';

-- Soru 4
-- Hangi kategoride kaç ürün var?

SELECT
    cat.CategoryName AS Kategori,
    COUNT(p.ProductID) AS UrunSayisi
FROM Categories cat
LEFT JOIN Products p
    ON cat.CategoryID = p.CategoryID
GROUP BY cat.CategoryName;

-- Soru 5
-- Her müþterinin þirkete kazandýrdýðý toplam ciro

SELECT
    c.FullName AS MusteriAdi,
    SUM(o.TotalAmount) AS ToplamCiro
FROM Customers c
INNER JOIN Orders o
    ON c.CustomerID = o.CustomerID
GROUP BY c.FullName
ORDER BY ToplamCiro DESC;

-- Soru 6
-- Sipariþlerin üzerinden kaç gün geçti?

SELECT
    OrderID,
    OrderDate,
    DATEDIFF(DAY, OrderDate, GETDATE()) AS GecenGunSayisi
FROM Orders;
GO
CREATE VIEW vw_SiparisOzet AS
SELECT
    c.FullName AS MusteriAdi,
    o.OrderDate AS SiparisTarihi,
    p.ProductName AS UrunAdi,
    od.Quantity AS Adet
FROM Customers c
INNER JOIN Orders o
    ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od
    ON o.OrderID = od.OrderID
INNER JOIN Products p
    ON od.ProductID = p.ProductID;
GO 
    BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak'
WITH INIT;
