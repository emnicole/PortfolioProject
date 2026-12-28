Select * 
From NashvilleHousing

-- Standardize Date Format
Select SaleDate, Convert(Date, SaleDate)
From NashvilleHousing

Update NashvilleHousing
Set SaleDate = Convert(Date, SaleDate)

-- Populate Property Address Data
Select *
From NashvilleHousing
---Where PropertyAddress is Null 
Order By ParcelID

Select a.ParcelID , a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL (a.propertyaddress, b.PropertyAddress)
From NashvilleHousing a
JOIN NashvilleHousing b
	on a.ParcelID = b.ParcelID
	and a.UniqueID <> b.UniqueID
where a.PropertyAddress is null

Update a
SET PropertyAddress = ISNULL (a.propertyaddress, b.PropertyAddress)
From NashvilleHousing a
JOIN NashvilleHousing b
	on a.ParcelID = b.ParcelID
	and a.UniqueID <> b.UniqueID
where a.PropertyAddress is null
  
Select *
From NashvilleHousing
where PropertyAddress is null

-- Breaking out addresses into individual columns (Address, City, State)
Select PropertyAddress
From NashvilleHousing
---Where PropertyAddress is Null 
--Order By ParcelID

Select
SUBSTRING (PropertyAddress,1, CHARINDEX (',', PropertyAddress)-1 ) as Address,
SUBSTRING (PropertyAddress, CHARINDEX (',', PropertyAddress) +1 , LEN(PropertyAddress)) as City
From NashvilleHousing

Alter Table NashvilleHousing 
Add PropertySplitAddress Nvarchar(255);

Update NashvilleHousing
Set PropertySplitAddress = SUBSTRING (PropertyAddress,1, CHARINDEX (',', PropertyAddress)-1 ) 

Alter Table NashvilleHousing 
Add PropertySplitCity Nvarchar(255);

Update NashvilleHousing
Set PropertySplitCity = SUBSTRING (PropertyAddress, CHARINDEX (',', PropertyAddress) +1 , LEN(PropertyAddress))

Select *
From NashvilleHousing

-- Updating Owner Address
Select
PARSENAME(REPLACE (OwnerAddress,',','.'),3) as Owner
,PARSENAME(REPLACE (OwnerAddress,',','.'),2)
,PARSENAME(REPLACE (OwnerAddress,',','.'),1)
From NashvilleHousing 

Alter Table NashvilleHousing 
Add OwnerSplitAddress Nvarchar(255);

Update NashvilleHousing
Set OwnerSplitAddress = PARSENAME(REPLACE (OwnerAddress,',','.'),3)

Alter Table NashvilleHousing 
Add OwnerSplitCity Nvarchar(255);

Update NashvilleHousing
Set OwnerSplitCity = PARSENAME(REPLACE (OwnerAddress,',','.'),2)

Alter Table NashvilleHousing 
Add OwnerSplitState Nvarchar(255);

Update NashvilleHousing
Set OwnerSplitState = PARSENAME(REPLACE (OwnerAddress,',','.'),1)

Select *
from NashvilleHousing

-- Change Y and N To Yes and No in "Sold as Vacant" field

ALTER TABLE NashvilleHousing
ALTER COLUMN SoldAsVacant nvarchar(255);

UPDATE NashvilleHousing
SET SoldAsVacant = CASE 
    WHEN SoldAsVacant = '1' THEN 'Yes'
    WHEN SoldAsVacant = '0' THEN 'No'
    ELSE SoldAsVacant
END;

Select *
fROM NashvilleHousing

-- Remove Duplicates

with RowNumCTE as (
Select  *,
	Row_number() over (
	Partition by ParcelId, 
	PropertyAddress, 
	SalePrice, 
	SaleDate, 
	LegalReference
	order  by 
		uniqueID
		) row_num
From NashvilleHousing 
--order by ParcelId
)
DELETE 
From RowNumCTE
WHERE row_num >1 

-- Delete unused columns 

Alter Table NashvilleHousing 
Drop Column OwnerAddress, TaxDistrict, PropertyAddress 

Select *
fROM NashvilleHousing