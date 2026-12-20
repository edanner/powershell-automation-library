--DBSERVER	PDBSQLGWF01\MDM
--DB		MFIMDS
--PROD TABLE		[dbo].[DataMaster_Store_GERSRPT_MFI_MASTER_STORES]
--Validation View	[dbo].[uviw_DataMaster_Store_GERSRPT_MFI_MASTER_STORES]
SELECT 

       prd.[Sales_L0_Name] as [Division]
	  ,val.[Sales_L0_Name] as [val_Division]
      ,prd.[Sales_L2_Name] as [Region]
	  ,val.[Sales_L2_Name] as [val_Region]
      ,prd.[Sales_L3_Name] as [Market]
	  ,val.[Sales_L3_Name] as [val_Market]
      ,prd.[Sales_L4_Name] as [District]
	  ,val.[Sales_L4_Name] as [val_District]
      ,prd.[Market_Num] as [MarketCode]
	  ,val.[Market_Num] as [val_MarketCode]
      ,prd.[Store_Num]
      ,prd.[Store_Status_Code]
      ,prd.[Store_Status_Name]
  
  

FROM [dbo].[DataMaster_Store_GERSRPT_MFI_MASTER_STORES] prd
LEFT OUTER JOIN [dbo].[uviw_DataMaster_Store_GERSRPT_MFI_MASTER_STORES] val
	ON prd.Store_Num = val.Store_Num
	
	where prd.[Store_Status_name] <> 'Closed'
	order by Division

--where val.Sales_L0_Name <> prd.Sales_L0_Name
--where val.RegionName <> prd.RegionName
--where val.Marketname <> prd.MarketName
--where val.DistrictName <> prd.DistrictName

