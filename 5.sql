WITH OrderCount (CustomerID, SalesOrderID, ProductCount) AS
(SELECT CustomerID, SOD.SalesOrderID, COUNT(ProductID) AS PoductCount
FROM Sales.SalesOrderDetail AS SOD
JOIN Sales.SalesOrderHeader AS SOH
ON SOD.SalesOrderID = SOH.SalesOrderID
GROUP BY CustomerID, SOD.SalesOrderID)


  
SELECT CustomerID, AVG(ProductCount)
FROM OrderCount
GROUP BY CustomerID
ORDER BY CustomerID ASC 

WITH Krinj (CustomerID, ProductID, ProductCount) AS (
SELECT CustomerID, ProductID, COUNT(*) AS ProductCount
FROM Sales.SalesOrderDetail AS SOD
JOIN Sales.SalesOrderHeader AS SOH
ON SOD.SalesOrderID = SOH.SalesOrderID
GROUP BY CustomerID, ProductID), 

OrderCount (CustomerID, SalesOrderID, ProductCount) AS(
SELECT CustomerID, SOD.SalesOrderID, COUNT(ProductID) AS PoductCount
FROM Sales.SalesOrderDetail AS SOD
JOIN Sales.SalesOrderHeader AS SOH
ON SOD.SalesOrderID = SOH.SalesOrderID
GROUP BY CustomerID, SOD.SalesOrderID)

SELECT CustomerID, ProductCount
FROM OrderCount



WITH ProductInfo(ProductName, ProductCount, CustomerCount) AS
(SELECT P.Name AS ProductName, COUNT(DISTINCT SOH.CustomerID) AS CustomerCount, COUNT(DISTINCT SOD.SalesOrderID) AS ProductCount
FROM Production.Product AS P
JOIN Sales.SpecialOfferProduct AS SOP
ON P.ProductID = SOP.ProductID
JOIN Sales.SalesOrderDetail AS SOD
ON SOP.ProductID = SOD.ProductID
JOIN Sales.SalesOrderHeader AS SOH
ON SOD.SalesOrderID = SOH.SalesOrderID
GROUP BY P.Name)

SELECT ProductName, ProductCount, CustomerCount
FROM ProductInfo


with orderInfo(CustomerID, OrderID, ProductID, CategoryID) as (
  select h.CustomerID, h.SalesOrderID, d.ProductID, ps.ProductCategoryID from Sales.SalesOrderHeader as h
  join Sales.SalesOrderDetail as d
  on d.SalesOrderID=h.SalesOrderID
  join Production.Product as p
  on p.ProductID=d.ProductID
  join Production.ProductSubcategory as ps
  on ps.ProductSubcategoryID=p.ProductSubcategoryID
), customersPerCategory(CategoryID, customers) as (
  select CategoryID, count(distinct(customerID)) from orderInfo
  group by CategoryID
), customersPerProduct(ProductID, customers) as (
  select ProductID, count(distinct(CustomerID)) from orderInfo
  group by ProductID
), salesPerProduct(ProductID, sales) as (
  select ProductID, count(distinct(OrderID)) from orderInfo
  group by ProductID
)
select distinct oi.ProductID, sales, cast(cpp.customers as float)/cpc.customers from orderInfo as oi
join customersPerCategory as cpc on cpc.CategoryID=oi.CategoryID
join customersPerProduct as cpp on cpp.ProductID=oi.ProductID
join salesPerProduct as spp on spp.ProductID=oi.ProductID



with orderInfo(CustomerID, OrderID, ProductID, subcatID) as (
  select h.CustomerID, h.SalesOrderID, d.ProductID, ps.ProductSubcategoryID from Sales.SalesOrderHeader as h
  join Sales.SalesOrderDetail as d
  on d.SalesOrderID=h.SalesOrderID
  join Production.Product as p
  on p.ProductID=d.ProductID
  join Production.ProductSubcategory as ps
  on ps.ProductSubcategoryID=p.ProductSubcategoryID
), subcatsPerOrder(OrderID, subcatsPerOrder) as (
  select OrderId, count(distinct(subcatID)) from orderInfo
  group by OrderID
), subcatsPerCustomer(CustomerID, subcatsPerCustomer) as (
  select CustomerID, count(distinct(subcatID)) from orderInfo
  group by CustomerID
), shitCustomers(CustomerID) as (
  select CustomerID from orderInfo
  group by CustomerID, OrderID
  having count(distinct(subcatID))>3
)
select distinct oi.CustomerID, spo.subcatsPerOrder, spc.subcatsPerCustomer from orderInfo as oi
join subcatsPerOrder as spo on spo.OrderID=oi.OrderID
join subcatsPerCustomer as spc on spc.CustomerID=oi.CustomerID
where oi.CustomerID not in (
  select customerID from shitCustomers
)
with prodInfo(ProductID, ProductName, CategoryID, CategoryName) as
(
  select p.ProductId, p.Name, pc.ProductCategoryID, pc.Name from Production.Product as p
  join Production.ProductSubcategory as ps
  on p.ProductSubcategoryID=ps.ProductSubcategoryID
  join Production.ProductCategory as pc
  on pc.ProductCategoryID=ps.ProductCategoryID
), productsPerCategory(CategoryID, prodCount) as (
  select CategoryID, count(*) from prodInfo
  group by CategoryID
)
select ProductName, CategoryName, ppc.prodCount
from prodInfo as pinfo
join productsPerCategory as ppc
on ppc.CategoryID=pinfo.CategoryID



with orderInfo(CustomerID, OrderID, ProductID) as (
  select h.CustomerID, h.SalesOrderID, d.ProductID from Sales.SalesOrderHeader as h
  join Sales.SalesOrderDetail as d
  on d.SalesOrderID=h.SalesOrderID
), productsPerCustomer(CustomerID, productCount) as (
  select CustomerID, count(distinct ProductID) from orderInfo
  group by CustomerID
), ordersPerCustomer(CustomerID, orderCount) as (
  select CustomerID, count(distinct OrderID) from orderInfo
  group by CustomerID
)
select distinct oi.CustomerID, productCount, orderCount from orderInfo as oi
join productsPerCustomer as ppc
on oi.CustomerID=ppc.CustomerID
join ordersPerCustomer as opc
on oi.CustomerID=opc.CustomerID



with shitCustomers(CustomerID, ProductID) as (
  select h.CustomerID, d.ProductID from Sales.SalesOrderHeader as h
  join Sales.SalesOrderDetail as d
  on d.SalesOrderID=h.SalesOrderID
  group by h.CustomerID, d.ProductID
  having count(*)=1
) select distinct CustomerID from Sales.SalesOrderHeader
where CustomerID not in (
  select sc.CustomerID from shitCustomers as sc
)



with orderCount(CustomerID, orderCount) as (
  select CustomerID, count(*) from Sales.SalesOrderHeader
  group by CustomerID
), averageOrderSum(CustomerID, avgSum) as (
  select CustomerID, avg(Subtotal) from Sales.SalesOrderHeader
  group by CustomerID
), halfCount(halfCount) as (
  select cast(count(*) as float)/2 from Production.ProductSubcategory
), goodCustomers(CustomerID) as (
  select CustomerID from Sales.SalesOrderHeader as h
  join Sales.SalesOrderDetail as d
  on h.SalesOrderID=d.SalesOrderID
  join Production.Product as p
  on p.ProductID=d.ProductID
  group by CustomerID
  having count(distinct(p.ProductSubcategoryID)) > (select halfCount from halfCount)
)
select distinct gc.CustomerID, orderCount, avgSum from goodCustomers as gc
join orderCount as oc on oc.CustomerID=gc.CustomerID
join averageOrderSum as aos on aos.CustomerID=gc.CustomerID



with totalCustomers(totalCustomers) as (
  select count(distinct CustomerID) from Sales.SalesOrderHeader
), customersPerProduct(productId, customerCount) as (
  select d.ProductID, count(distinct h.CustomerID) from Sales.SalesOrderDetail as d
  join Sales.SalesOrderHeader as h
  on h.SalesOrderID=d.SalesOrderID
  group by d.ProductID
)
select distinct ProductID, cast(customerCount as float)/(select totalCustomers from totalCustomers) from customersPerProduct



with prodInfo(productId, productName, categoryID, categoryName, CustomerID) as (
  select p.ProductID, p.Name, pc.ProductCategoryID, pc.Name, h.CustomerID from Sales.SalesOrderDetail as d
  join Sales.SalesOrderHeader as h
  on d.SalesOrderID=h.SalesOrderID
  join Production.Product as p
  on p.ProductID=d.ProductID
  join Production.ProductSubcategory as ps
  on ps.ProductSubcategoryID=p.ProductSubcategoryID
  join Production.ProductCategory as pc
  on pc.ProductCategoryID=ps.ProductCategoryID
), productsPerCategory(categoryID, productsPerCategory) as (
  select categoryId, count(distinct(productId)) from prodInfo
  group by categoryID
), customersPerProduct(productID, customersPerProduct) as (
  select ProductID, count(distinct(customerID)) from prodInfo
  group by productId
)
select distinct p.ProductID, p.productName, p.categoryName, ppc.productsPerCategory, cpp.customersPerProduct from prodInfo as p
join productsPerCategory as ppc on ppc.categoryID=p.categoryID
join customersPerProduct as cpp on cpp.productID=p.productId
with orderInfo(OrderID, CategoryID, SubcatID) as (
  select d.SalesOrderID, ps.ProductCategoryID, ps.ProductSubcategoryID from Sales.SalesOrderDetail as d
  join Production.Product as p
  on p.ProductID=d.ProductID
  join production.ProductSubcategory as ps
  on ps.ProductSubcategoryID=p.ProductSubcategoryID
), categoryPerOrder(OrderID, categoryPerOrder) as (
  select OrderID, count(distinct(CategoryID)) from orderInfo
  group by OrderID
), subCatPerOrder(OrderID, subCatPerOrder) as (
  select OrderID, count(distinct(SubcatID)) from orderInfo
  group by OrderID
)
select distinct oi.OrderID, categoryPerOrder, subCatPerOrder from orderInfo as oi
join categoryPerOrder as cpo on cpo.OrderID=oi.OrderID
join subCatPerOrder as spo on spo.OrderID=oi.OrderID



with productInfo(productId, productName, productColor, subcatId, subcatName) as (
  select p.ProductId, p.Name, p.Color, ps.ProductSubcategoryID, ps.Name from Production.Product as p
  join Production.ProductSubcategory as ps
  on p.ProductSubcategoryID=ps.ProductSubcategoryID
), productsPerSubcat(subcatId, productsPerSubcat) as (
  select subcatId, count(productId) from productInfo
  group by subcatId
), productsPerColor(productColor, productsPerColor) as (
  select productColor, count(productId) from productInfo
  group by productColor
)
select productName, subcatName, productsPerSubcat, productsPerColor from productInfo as pin
join productsPerSubcat as pps on pin.subcatId=pps.subcatId
join productsPerColor as ppc on pin.productColor=ppc.productColor



with productInfo(productId, productName, subcatId, subcatName, customerId, orderId) as (
  select p.ProductId, p.Name, ps.ProductSubcategoryID, ps.Name, h.CustomerID, h.SalesOrderID from Production.Product as p
  join Production.ProductSubcategory as ps
  on p.ProductSubcategoryID=ps.ProductSubcategoryID
  join Sales.SalesOrderDetail as d
  on d.ProductID=p.ProductID
  join Sales.SalesOrderHeader as h
  on h.SalesOrderID=d.SalesOrderID
), CountPerProduct(productId, customerCount, orderCount) as (
  select productId, count(distinct(customerId)), count(distinct(orderId)) from productInfo
  group by productId
)
select distinct pin.productId, productName, subcatName, orderCount, customerCount from productInfo as pin
join countPerProduct as cpp on cpp.productId=pin.productId



with goodChecks(orderID) as (
  select SalesOrderID from Sales.SalesOrderDetail as d
  join Production.Product as p on p.ProductID=d.ProductID
  group by SalesOrderID
  having count(distinct(p.ProductSubcategoryID))>=2
)
select h.CustomerID, count(*) as 'goodChecks' from Sales.SalesOrderHeader as h
join goodChecks as gc on gc.orderID=h.SalesOrderID
group by h.CustomerID
