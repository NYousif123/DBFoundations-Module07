--*************************************************************************--
-- Title: Assignment07
-- Author: NYousif
-- Desc: This file demonstrates how to use Functions
-- Change Log: When,Who,What
-- 2017-01-01,NYousif,Created File
--**************************************************************************--
Begin Try
	Use Master;
	If Exists(Select Name From SysDatabases Where Name = 'Assignment07DB_NYousif')
	 Begin 
	  Alter Database [Assignment07DB_NYousif] set Single_user With Rollback Immediate;
	  Drop Database Assignment07DB_NYousif;
	 End
	Create Database Assignment07DB_NYousif;
End Try
Begin Catch
	Print Error_Number();
End Catch
go
Use Assignment07DB_NYousif;

-- Create Tables (Module 01)-- 
Create Table Categories
([CategoryID] [int] IDENTITY(1,1) NOT NULL 
,[CategoryName] [nvarchar](100) NOT NULL
);
go

Create Table Products
([ProductID] [int] IDENTITY(1,1) NOT NULL 
,[ProductName] [nvarchar](100) NOT NULL 
,[CategoryID] [int] NULL  
,[UnitPrice] [money] NOT NULL
);
go

Create Table Employees -- New Table
([EmployeeID] [int] IDENTITY(1,1) NOT NULL 
,[EmployeeFirstName] [nvarchar](100) NOT NULL
,[EmployeeLastName] [nvarchar](100) NOT NULL 
,[ManagerID] [int] NULL  
);
go

Create Table Inventories
([InventoryID] [int] IDENTITY(1,1) NOT NULL
,[InventoryDate] [Date] NOT NULL
,[EmployeeID] [int] NOT NULL
,[ProductID] [int] NOT NULL
,[ReorderLevel] int NOT NULL -- New Column 
,[Count] [int] NOT NULL
);
go

-- Add Constraints (Module 02) -- 
Begin  -- Categories
	Alter Table Categories 
	 Add Constraint pkCategories 
	  Primary Key (CategoryId);

	Alter Table Categories 
	 Add Constraint ukCategories 
	  Unique (CategoryName);
End
go 

Begin -- Products
	Alter Table Products 
	 Add Constraint pkProducts 
	  Primary Key (ProductId);

	Alter Table Products 
	 Add Constraint ukProducts 
	  Unique (ProductName);

	Alter Table Products 
	 Add Constraint fkProductsToCategories 
	  Foreign Key (CategoryId) References Categories(CategoryId);

	Alter Table Products 
	 Add Constraint ckProductUnitPriceZeroOrHigher 
	  Check (UnitPrice >= 0);
End
go

Begin -- Employees
	Alter Table Employees
	 Add Constraint pkEmployees 
	  Primary Key (EmployeeId);

	Alter Table Employees 
	 Add Constraint fkEmployeesToEmployeesManager 
	  Foreign Key (ManagerId) References Employees(EmployeeId);
End
go

Begin -- Inventories
	Alter Table Inventories 
	 Add Constraint pkInventories 
	  Primary Key (InventoryId);

	Alter Table Inventories
	 Add Constraint dfInventoryDate
	  Default GetDate() For InventoryDate;

	Alter Table Inventories
	 Add Constraint fkInventoriesToProducts
	  Foreign Key (ProductId) References Products(ProductId);

	Alter Table Inventories 
	 Add Constraint ckInventoryCountZeroOrHigher 
	  Check ([Count] >= 0);

	Alter Table Inventories
	 Add Constraint fkInventoriesToEmployees
	  Foreign Key (EmployeeId) References Employees(EmployeeId);
End 
go

-- Adding Data (Module 04) -- 
Insert Into Categories 
(CategoryName)
Select CategoryName 
 From Northwind.dbo.Categories
 Order By CategoryID;
go

Insert Into Products
(ProductName, CategoryID, UnitPrice)
Select ProductName,CategoryID, UnitPrice 
 From Northwind.dbo.Products
  Order By ProductID;
go

Insert Into Employees
(EmployeeFirstName, EmployeeLastName, ManagerID)
Select E.FirstName, E.LastName, IsNull(E.ReportsTo, E.EmployeeID) 
 From Northwind.dbo.Employees as E
  Order By E.EmployeeID;
go

Insert Into Inventories
(InventoryDate, EmployeeID, ProductID, [Count], [ReorderLevel]) -- New column added this week
Select '20170101' as InventoryDate, 5 as EmployeeID, ProductID, UnitsInStock, ReorderLevel
From Northwind.dbo.Products
UNIOn
Select '20170201' as InventoryDate, 7 as EmployeeID, ProductID, UnitsInStock + 10, ReorderLevel -- Using this is to create a made up value
From Northwind.dbo.Products
UNIOn
Select '20170301' as InventoryDate, 9 as EmployeeID, ProductID, abs(UnitsInStock - 10), ReorderLevel -- Using this is to create a made up value
From Northwind.dbo.Products
Order By 1, 2
go


-- Adding Views (Module 06) -- 
Create View vCategories With SchemaBinding
 AS
  Select CategoryID, CategoryName From dbo.Categories;
go
Create View vProducts With SchemaBinding
 AS
  Select ProductID, ProductName, CategoryID, UnitPrice From dbo.Products;
go
Create View vEmployees With SchemaBinding
 AS
  Select EmployeeID, EmployeeFirstName, EmployeeLastName, ManagerID From dbo.Employees;
go
Create View vInventories With SchemaBinding 
 AS
  Select InventoryID, InventoryDate, EmployeeID, ProductID, ReorderLevel, [Count] From dbo.Inventories;
go

-- Show the Current data in the Categories, Products, and Inventories Tables
Select * From vCategories;
go
Select * From vProducts;
go
Select * From vEmployees;
go
Select * From vInventories;
go

/********************************* Questions and Answers *********************************/
Print
'NOTES------------------------------------------------------------------------------------ 
 1) You must use the BASIC views for each table.
 2) To make sure the Dates are sorted correctly, you can use Functions in the Order By clause!
------------------------------------------------------------------------------------------'
-- Question 1 (5% of pts):
-- Show a list of Product names and the price of each product.
-- Use a function to format the price as US dollars.
-- Order the result by the product name.

--Select * From vProducts
--Select ProductName, UnitPrice From vProducts

Select
	ProductName,
	'$' + Convert(varchar(100), UnitPrice) As UnitPrice 
From vProducts
Order by ProductName
Go


-- Question 2 (10% of pts): 
-- Show a list of Category and Product names, and the price of each product.
-- Use a function to format the price as US dollars.
-- Order the result by the Category and Product.
-- <Put Your Code Here> --

Select 
	CategoryName,
	ProductName,
	'$' + Convert(varchar(100), UnitPrice) As UnitPrice
From vProducts as p
	Inner Join vCategories as c
	On c.CategoryID = p.CategoryID
Order By CategoryName, ProductName
Go

-- Question 3 (10% of pts): 
-- Use functions to show a list of Product names, each Inventory Date, and the Inventory Count.
-- Format the date like 'January, 2017'.
-- Order the results by the Product and Date.

Select
	ProductName, 
	DateName (MM, InventoryDate) + ', ' + DateName (YY,InventoryDate) AS InventoryDate, 
	Count As InventoryCount 
From vInventories as I
	Inner Join vProducts as p
	On I.ProductID = p.ProductID
Order By 
	ProductName,
	YEAR(InventoryDate),
	MONTH(InventoryDate), 
	InventoryCount
Go

-- Question 4 (10% of pts): 
-- CREATE A VIEW called vProductInventories. 
-- Shows a list of Product names, each Inventory Date, and the Inventory Count. 
-- Format the date like 'January, 2017'.
-- Order the results by the Product and Date.

Go
Create View vProductInventories 
As
Select TOP 1000000
	ProductName, 
	DateName (MM, InventoryDate) + ', ' + DateName (YY,InventoryDate) AS InventoryDate, 
	Count As InventoryCount 
From Inventories as I
	Inner Join Products as p
	On I.ProductID = p.ProductID
Order By 
	ProductName,
	YEAR(InventoryDate),
	MONTH(InventoryDate), 
	InventoryCount
Go

Select * From vProductInventories

-- Question 5 (10% of pts): 
-- CREATE A VIEW called vCategoryInventories. 
-- Shows a list of Category names, Inventory Dates, and a TOTAL Inventory Count BY CATEGORY
-- Format the date like 'January, 2017'.
-- Order the results by the Product and Date.
Go
Create View vCategoryInventories
As
Select Top 1000000
	c.CategoryName,
	DateName (MM, I.InventoryDate) + ', ' + DateName (YY, I.InventoryDate) AS InventoryDate,
	SUM(I.[Count]) AS InventoryCountByCategory
From Inventories as I
	Inner Join Products as p
	On I.ProductID = p.ProductID
	Inner Join Categories as c
	on c.CategoryID = p.CategoryID
Group by 
	c.CategoryName,
	I.InventoryDate
Order By
	c.CategoryName,
	YEAR(I.InventoryDate),
	MONTH(I.InventoryDate),
	SUM(I.[Count]);
Go

Select * From vCategoryInventories


-- Question 6 (10% of pts): 
-- CREATE ANOTHER VIEW called vProductInventoriesWithPreviouMonthCounts. 
-- Show a list of Product names, Inventory Dates, Inventory Count, AND the Previous Month Count.
-- Use functions to set any January NULL counts to zero. 
-- Order the results by the Product and Date. 
-- This new view must use your vProductInventories view.

Go
Create View vProductInventoriesWithPreviousMonthCounts
As
Select Top 1000000
    ProductName,
    InventoryDate,
    InventoryCount,
    PreviousMonthCount = IIF(InventoryDate Like ('January%'), 0, IsNull(Lag(InventoryCount) Over (Order By ProductName, Year (InventoryDate)), 0))
From vProductInventories
Order By 
	1, Cast(InventoryDate as Date), 3;
Go

Select * From vProductInventoriesWithPreviousMonthCounts;


-- Question 7 (15% of pts): 
-- CREATE a VIEW called vProductInventoriesWithPreviousMonthCountsWithKPIs.
-- Show columns for the Product names, Inventory Dates, Inventory Count, Previous Month Count. 
-- The Previous Month Count is a KPI. The result can show only KPIs with a value of either 1, 0, or -1. 
-- Display months with increased counts as 1, same counts as 0, and decreased counts as -1. 
-- Varify that the results are ordered by the Product and Date.

Go
Create View vProductInventoriesWithPreviousMonthCountsWithKPIs
As
Select Top 1000000
    ProductName,
    InventoryDate,
    InventoryCount,
    PreviousMonthCount = ISNULL(LAG(InventoryCount) Over (Order By ProductName, Year (InventoryDate)), 0),
	CountsVsPreviousCountKPI = Case
	When InventoryCount < PreviousMonthCount Then -1
	When InventoryCount = PreviousMonthCount Then 0
	When InventoryCount > PreviousMonthCount Then 1
	End
From vProductInventoriesWithPreviousMonthCounts
Order By 1, Month (InventoryDate), 3;
Go

Select * From vProductInventoriesWithPreviousMonthCountsWithKPIs;

-- Question 8 (25% of pts): 
-- CREATE a User Defined Function (UDF) called fProductInventoriesWithPreviousMonthCountsWithKPIs.
-- Show columns for the Product names, Inventory Dates, Inventory Count, the Previous Month Count. 
-- The Previous Month Count is a KPI. The result can show only KPIs with a value of either 1, 0, or -1. 
-- Display months with increased counts as 1, same counts as 0, and decreased counts as -1. 
-- The function must use the ProductInventoriesWithPreviousMonthCountsWithKPIs view.
-- Varify that the results are ordered by the Product and Date.


Go
Create Function dbo.fProductInventoriesWithPreviousMonthCountsWithKPIs (@KPIValue int)
Returns Table
As 
Return 
Select TOP 1000000
    ProductName,
    InventoryDate,
    InventoryCount,
    PreviousMonthCount,
	CountsVsPreviousCountKPI 
From vProductInventoriesWithPreviousMonthCountsWithKPIs
Where CountsVsPreviousCountKPI = @KPIValue
Go

Select * From fProductInventoriesWithPreviousMonthCountsWithKPIs(1);
Select * From fProductInventoriesWithPreviousMonthCountsWithKPIs(0);
Select * From fProductInventoriesWithPreviousMonthCountsWithKPIs(-1);


/***************************************************************************************/