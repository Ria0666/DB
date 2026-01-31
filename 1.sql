SELECT  Color, COUNT(Color)
FROM Production.Product
WHERE Color IS NOT NULL AND ListPrice >= 30
GROUP BY Color

SELECT Color, MIN(ListPrice)
FROM Production.Product
WHERE Color IS NOT NULL
GROUP BY Color
HAVING MIN(ListPrice) > 100

SELECT ProductSubcategoryID, COUNT(*)
FROM Production.Product
WHERE ProductSubcategoryID IS NOT NULL
GROUP BY ProductSubcategoryID
ORDER BY ProductSubcategoryID

SELECT ProductID, COUNT(LineTotal)
FROM Sales.SalesOrderDetail
WHERE ProductID IS NOT NULL
GROUP BY ProductID

SELECT ProductID, COUNT(LineTotal) as 'SalesFacts'
FROM Sales.SalesOrderDetail
WHERE ProductID IS NOT NULL
GROUP BY ProductID
HAVING COUNT(LineTotal) > 5

SELECT CustomerID
FROM Sales.SalesOrderHeader
GROUP BY CustomerID, OrderDate
HAVING COUNT(SalesOrderID) > 1
ORDER BY CustomerID

SELECT SalesOrderID, COUNT(*) as 'ProductCount'
FROM Sales.SalesOrderDetail
WHERE SalesOrderID IS NOT NULL
GROUP BY SalesOrderID
HAVING COUNT(*) > 3

SELECT ProductID, COUNT(*) as 'ProductCount'
FROM Sales.SalesOrderDetail
GROUP BY ProductID
HAVING COUNT(*) > 3

SELECT ProductID, COUNT(*) as 'ProductCount'
FROM Sales.SalesOrderDetail
GROUP BY ProductID
HAVING COUNT(*) IN (3, 5)

SELECT ProductSubcategoryID, COUNT(*) as 'ProductCount'
FROM Production.Product
WHERE ProductSubcategoryID IS NOT NULL
GROUP BY ProductSubcategoryID
HAVING COUNT(*) > 10

SELECT ProductID
FROM Sales.SalesOrderDetail
WHERE OrderQty = 1
GROUP BY ProductID
ORDER BY ProductID

SELECT TOP 1 SalesOrderID, COUNT(*)
FROM Sales.SalesOrderDetail
GROUP BY SalesOrderID
ORDER BY COUNT(*) DESC

SELECT TOP 1 SalesOrderID, UnitPrice
FROM Sales.SalesOrderDetail
GROUP BY SalesOrderID, UnitPrice
ORDER BY UnitPrice DESC

SELECT ProductSubcategoryID, COUNT(*) as 'ProductCount'
FROM Production.Product
WHERE ProductSubcategoryID IS NOT NULL AND Color IS NOT NULL
GROUP BY ProductSubcategoryID

SELECT Color, COUNT(*) as 'ProductCount'
FROM Production.Product
WHERE Color IS NOT NULL
GROUP BY Color
ORDER BY COUNT(*) DESC

SELECT ProductID, COUNT(*) as 'ProductCount'
FROM Sales.SalesOrderDetail
WHERE OrderQty > 1
GROUP BY ProductID
HAVING COUNT(*) > 2
ORDER BY ProductID
