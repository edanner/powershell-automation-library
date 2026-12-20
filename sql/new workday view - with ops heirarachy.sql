USE [AD_User_Mgmt]
GO

/****** Object:  View [dbo].[Workday_Employees]    Script Date: 12/2/2020 1:54:46 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[Workday_Employees]
AS

WITH cte_EmployeeMasterRES as
(SELECT 
      wd.[EmployeeNumber]
      ,REPLACE(wd.[WorkerType], '_ID', '') As WorkerType
      ,wd.[LegacyCompany]
	  ,wd.[ActiveDirectoryId]
      ,wd.[EmployeeName]
	  ,wd.[EmployeeName] + ' (' + wd.[EmployeeNumber] + ')' As Unique_Employee_Name
	  ,CASE
	       WHEN wd.[MiddleName] IS NOT NULL THEN wd.[LastName] + ', ' + wd.[PreferredFirstName] + ' ' + UPPER(SUBSTRING(wd.[MiddleName], 1, 1)) + '. (' + wd.[EmployeeNumber] + ')' 
		   ELSE wd.[LastName] + ', ' + wd.[PreferredFirstName] + ' (' + wd.[EmployeeNumber] + ')' 
	   END AS [Unique_Employee_PreferredName]
      ,wd.[FirstName]
      ,wd.[PreferredFirstName]
      ,wd.[MiddleName]
      ,wd.[LastName]
      ,wd.[Status]
	  ,CASE wd.[Status]
	       WHEN 'A' THEN 'Active'
		   WHEN 'L' THEN 'Leave of Absence'
		   WHEN 'T' THEN 'Terminated'
		END AS StatusDetail
      ,REPLACE(REPLACE(REPLACE(wd.[JobTitle],',',''),'.',''),'&','and') As JobTitle
	  ,'Job Title - ' + REPLACE(REPLACE(REPLACE(wd.[JobTitle],',',''),'.',''),'&','and') As Unique_Job_Title
      ,wd.[SupervisorEmployeeNumber]
	  ,(SELECT [sAMAccountName] FROM dbo.[AD-ACCOUNTS] WHERE [HRIS_ID] = wd.[SupervisorEmployeeNumber]) As SuperviserSamAccountName
      ,([SupervisorName] + ' (' + [SupervisorEmployeeNumber] + ')') AS UNIQUE_SUPERVISOR_NAME
	  ,wd.[SupervisorName]
      ,wd.[SupervisorFirstName]
      ,wd.[SupervisorMiddleName]
      ,wd.[SupervisorLastName]
      ,wd.[WorkdayUsername]
	  ,wd.[PrimaryWorkEmail]
	  ,'Workday' AS HRIS
	  ,wd.[JobFamilyName]
      ,wd.[JobFamilyGroupName]
      ,wd.[ManagementLevel]
      ,wd.[LocationName]
      ,wd.[LocationCode]
	  ,wd.[CompanyCode]
	  ,CASE 
			WHEN wd.[CostCenterCode] LIKE '%999' AND ISNUMERIC(wd.[LocationCode]) = 1 AND wd.CostCenterCode <> '095999' THEN wd.[LocationCode]
			WHEN JobFamilyGroupName = 'Logistics, Ops & Supply Chain'
                 AND DistrictName IS NULL
                 AND  ISNUMERIC([LocationCode]) = 1
                 AND LocationCode NOT IN ('200000', '300000','400000','500000')
                 AND CostCenterCode <> LocationCode
				 THEN wd.[LocationCode]
			ELSE wd.[CostCenterCode]
	   END AS CostCenterCode
	  ,'Warehouse - ' + wd.[CostCenterCode] AS UNIQUE_WAREHOUSE_NAME
	  ,wd.[OriginalHireDate]
      ,wd.[MostRecentHireDate]
      ,wd.[TerminationDate]
      ,wd.[ContinousServiceDate]
      ,wd.[CreatedDate]
	  ,wd.[Job_Profile_ID]
      ,wd.[JobFamily_ID]
      ,wd.[JobFamilyGroup_ID]
	  ,wd.[POSID]
FROM dbo.[EmployeeMasterRES] wd WITH(nolock)
),

cte_Organization as
(SELECT
      org.[Store_Num] AS [CostCenterCode]
       ,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(org.[Store_Name],'.',''),'?',''),',',''),'/','-'),':',' -') AS [CostCenter]
       ,org.[Market_Num] AS [MarketCode] -- market
       ,org.[Sales_L0_Name] AS [Division]--division
     ,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(org.[Sales_L1_Name],'.',''),'?',''),',',''),'/','-'),'_',' ') AS [Region] --region
     ,REPLACE(REPLACE(REPLACE(REPLACE(org.[Sales_L3_Name],'.',''),'?',''),',',''),'/','-') AS [Market] --market
    --3 ,REPLACE(org.[Sales_L4_Name], '/',' ') As [District] --district
	 ,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(org.[Operations_L0_Name],'.',''),'?',''),',',''),'/','-'),'_',' ') AS [OpsDivision] --Ops Division
	 ,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(org.[Operations_L1_Name],'.',''),'?',''),',',''),'/','-'),'_',' ') AS [OpsRegion] --Ops Region
	 ,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(org.[Operations_L3_Name],'.',''),'?',''),',',''),'/','-'),'_',' ') AS [OpsMarket] --Ops Market
     ,org.[Store_Num]
     ,org.[Store_Name]
     ,org.[Store_Status_Code]
       ,org.[Store_Closure_Date] 
        ,CASE Business_Line_ID
              WHEN 1 THEN 'Store'
              WHEN 4 THEN 'Warehouse'
           ELSE 'UNKNOWN'
         END AS LocationName
		 --- START
      ,CONCAT('Store - ',org.[Store_Name],' (',org.[Store_Num],')') AS [Unique_CostCenter_Name]
	  ,case
		when ISNUMERIC(RIGHT(REPLACE(org.[Sales_L4_Name], '/',' '),1)) = 1 then LEFT(REPLACE(org.[Sales_L4_Name], '/',' '),LEN(REPLACE(org.[Sales_L4_Name], '/',' '))-1)
		ELSE REPLACE(org.[Sales_L4_Name], '/',' ')
	  end As District
	  
	  ,case
		when ISNUMERIC(RIGHT(REPLACE(org.[Sales_L4_Name], '/',' '),1)) = 1 then CONCAT('District - ',LEFT(REPLACE(org.[Sales_L4_Name], '/',' '),LEN(REPLACE(org.[Sales_L4_Name], '/',' '))-1))
		ELSE CONCAT('District - ',REPLACE(org.[Sales_L4_Name], '/',' '))
	  end AS [Unique_District_Name]

      ,org.[Market_num]
      ,org.[Sales_L3_Name]
      ,CONCAT('Market - ',org.[Sales_L3_Name],' (',org.[Market_num],')') AS [Unique_Market_Name]
      ,CONCAT(org.[Market_num], ' - ', org.[Sales_L3_Name]) AS [Unique_Market_Org]
      ,org.[Sales_L1_Name]
      ,CONCAT('Region - ',org.[Sales_L1_Name]) AS [Unique_Region_Name]
	  ,CONCAT('Ops Division - ',org.[Operations_L0_Name]) AS [Unique_Ops_Division_Name]
	  ,CONCAT('Ops Region - ',org.[Operations_L1_Name]) AS [Unique_Ops_Region_Name]
	  ,CONCAT('Ops Market - ',org.[Operations_L3_Name]) AS [Unique_Ops_Market_Name]
      ,org.[Sales_L0_Name]
      ,'MDM_Organization' AS [Source]
	  		 ---END
FROM [PDBSQLMDS02].[MFIMDS].[dbo].[DataMaster_Store_GERSRPT_MFI_MASTER_STORES] org
WHERE [Store_Closure_Date] > (SELECT DATEADD(week, -5, GETDATE()))
or    [Store_Closure_Date] is null
and   [Store_Status_Code] <> 'P'
AND LEN([Store_Num]) = 6

)


SELECT wd.[ActiveDirectoryId] As AD_ID --Authoritative for [ActiveDirectoryID] in EmployeeMasterRES
	  ,wd.[POSID] AS MAX_ID
      ,wd.[PrimaryWorkEmail] AS Primary_Work_Email --Authoritative for [PrimaryWorkEmail] in EmployeeMasterRES
      ,wd.[EmployeeNumber]
      ,WorkerType
      ,wd.[LegacyCompany]
      ,wd.[EmployeeName]
	  ,wd.Unique_Employee_Name
	  ,wd.[Unique_Employee_PreferredName]
      ,wd.[FirstName]
      ,wd.[PreferredFirstName]
      ,wd.[MiddleName]
      ,wd.[LastName]
      ,wd.[Status]
	  ,wd.[StatusDetail]
	  ,JobTitle
	  ,Unique_Job_Title
      ,wd.[SupervisorEmployeeNumber]
	  ,SuperviserSamAccountName
      ,UNIQUE_SUPERVISOR_NAME
	  ,wd.[SupervisorName]
      ,wd.[SupervisorFirstName]
      ,wd.[SupervisorMiddleName]
      ,wd.[SupervisorLastName]
      ,wd.[WorkdayUsername]
	  ,HRIS
	  ,wd.[JobFamilyName]
      ,wd.[JobFamilyGroupName]
      ,wd.[ManagementLevel]
      ,wd.[LocationName]
      ,wd.[LocationCode]
	  ,wd.[CostCenterCode]
	  ,org.[CostCenter] AS CostCenterName
	  ,CASE
			WHEN org.[Division] is NULL and org2.[Division] is not null then org2.[Division]
			ELSE org.[Division]
		End As DivisionName
	  ,org.[OpsDivision]
	  ,org.[Unique_Ops_Division_Name]
		,CASE
			WHEN org.[CostCenterCode] like '%777' then org2.[Region]
			WHEN org.[Region] is NULL and org2.[Region] is not null then org2.[Region]
			ELSE org.[Region]
		End As RegionName
      ,org.[OpsRegion]
	  ,org.[Unique_Ops_Region_Name]
	  ,org.[MarketCode]
      ,org.Market As MarketName
	  ,CASE
			WHEN org.[District] is NULL and org2.District is not null then org2.District
			ELSE org.District
		End As DistrictName
	  ,wd.[CompanyCode]
	  ,CASE
			WHEN org.[Division] is NULL and org2.[Division] is not null then 'Division - ' + org2.[Division]
			ELSE 'Division - ' + org.[Division]
		End As UNIQUE_DIVISION_NAME
	  ,CASE
			WHEN org.[CostCenterCode] like '%777' then 'Region - ' + org2.[Region]
			WHEN org.[Region] is NULL and org2.[Region] is not null then 'Region - ' + org2.[Region]
			ELSE 'Region - ' + org.[Region]
		End As Unique_Region_Name
      ,org.[Unique_Market_Name]
	  ,org.[OpsMarket]
	  ,org.[Unique_Ops_Market_Name]
	  ,org.[Unique_Market_Org]
	  ,CASE
			WHEN org.[Unique_District_Name] is NULL and org2.[Unique_District_Name] is not null then org2.[Unique_District_Name]
			ELSE org.[Unique_District_Name]
		End As Unique_District_Name
	  ,org.[CostCenterCode] + ' - ' + org.[CostCenter] As Unique_Department_Name
	  ,'Department - ' + org.[CostCenter] + ' (' + org.[CostCenterCode] + ')' As Unique_Department_Name_Resource
	  ,org.[CostCenter] + ' (' + org.[CostCenterCode] + ')' As Unique_Department_Name_Corp
	  ,UNIQUE_WAREHOUSE_NAME
      --,wd.[RegionCode] As RegionCode_WD
	  ,org.[LocationName] AS LocationType	  
	  ,wd.[OriginalHireDate]
      ,wd.[MostRecentHireDate]
      ,wd.[TerminationDate]
      ,wd.[ContinousServiceDate]
      ,wd.[CreatedDate]
	  ,wd.[Job_Profile_ID]
      ,wd.[JobFamily_ID]
      ,wd.[JobFamilyGroup_ID]
FROM cte_EmployeeMasterRES wd
LEFT OUTER JOIN  cte_Organization AS org
ON wd.CostCenterCode = org.[CostCenterCode]
LEFT OUTER JOIN  cte_Organization AS org2
ON wd.LocationCode = org2.[CostCenterCode]

GO


