--create database

create database AirBNB_db

use AirBNB_db

-- ============================================
-- Create Dimension Tables
-- ============================================

-- ============================================
-- DimCity
-- ============================================

CREATE TABLE DimCity
(
    CityID INT IDENTITY(1,1) PRIMARY KEY,

    City VARCHAR(50) NOT NULL,

    Country VARCHAR(50) NOT NULL
);

-- ============================================
-- DimProperty
-- ============================================

CREATE TABLE DimProperty
(
    PropertyID INT IDENTITY(1,1) PRIMARY KEY,

    RoomType VARCHAR(50) NOT NULL,

    Bedrooms INT NOT NULL,

    PersonCapacity INT NOT NULL,

    AccommodationSize VARCHAR(30),

    GuestSatisfactionCategory VARCHAR(30),

    CleanlinessCategory VARCHAR(30)
);

-- ============================================
-- DimHost
-- ============================================

CREATE TABLE DimHost
(
    HostID INT IDENTITY(1,1) PRIMARY KEY,

    HostIsSuperhost BIT NOT NULL,

    HostType VARCHAR(30),

    Multi BIT,

    Biz BIT
);

-- ============================================
-- DimStayType
-- ============================================

CREATE TABLE DimStayType
(
    StayTypeID INT IDENTITY(1,1) PRIMARY KEY,

    IsWeekend BIT NOT NULL
);

-- ============================================
-- DimLocation
-- ============================================

CREATE TABLE DimLocation
(
    LocationID INT IDENTITY(1,1) PRIMARY KEY,

    DistanceCategory VARCHAR(30),

    MetroDistanceCategory VARCHAR(30),

    Latitude DECIMAL(9,6) NOT NULL,

    Longitude DECIMAL(9,6) NOT NULL
);
ALTER TABLE DimLocation
ALTER COLUMN Latitude DECIMAL(9,5) NOT NULL;

ALTER TABLE DimLocation
ALTER COLUMN Longitude DECIMAL(9,5) NOT NULL;
-- ============================================
-- Create Fact Table
-- ============================================

CREATE TABLE FactListings
(
    -- Primary Key
    ListingID INT IDENTITY(1,1) PRIMARY KEY,

    -- Foreign Keys
    CityID INT NOT NULL,

    PropertyID INT NOT NULL,

    HostID INT NOT NULL,

    StayTypeID INT NOT NULL,

    LocationID INT NOT NULL,

    -- Measures
    RealSum DECIMAL(10,2) NOT NULL,

    PricePerPerson DECIMAL(10,2) NOT NULL,

    CleanlinessRating DECIMAL(5,2) NOT NULL,

    GuestSatisfactionOverall DECIMAL(5,2) NOT NULL,

    Dist DECIMAL(10,4) NOT NULL,

    MetroDist DECIMAL(10,4) NOT NULL,

    AttrIndex DECIMAL(10,4) NOT NULL,

    RestIndex DECIMAL(10,4) NOT NULL,

    -- Foreign Keys
    CONSTRAINT FK_Fact_City
        FOREIGN KEY (CityID)
        REFERENCES DimCity(CityID),

    CONSTRAINT FK_Fact_Property
        FOREIGN KEY (PropertyID)
        REFERENCES DimProperty(PropertyID),

    CONSTRAINT FK_Fact_Host
        FOREIGN KEY (HostID)
        REFERENCES DimHost(HostID),

    CONSTRAINT FK_Fact_StayType
        FOREIGN KEY (StayTypeID)
        REFERENCES DimStayType(StayTypeID),

    CONSTRAINT FK_Fact_Location
        FOREIGN KEY (LocationID)
        REFERENCES DimLocation(LocationID)
);


----------------------------------------
--fill dimention tables

--DimCity

insert into DimCity(City , Country)
select distinct city , country
from Airbnb_Master
order by city

select * from DimCity

--DimProperty

INSERT INTO DimProperty
(
    RoomType,
    Bedrooms,
    PersonCapacity,
    AccommodationSize,
    GuestSatisfactionCategory,
    CleanlinessCategory
)

SELECT DISTINCT

    room_type,
    bedrooms,
    person_capacity,
    accommodation_size,
    guest_satisfaction_category,
    cleanliness_category

FROM Airbnb_Master;

select * from DimProperty

--DimHost

INSERT INTO DimHost
(
    HostIsSuperhost,
    HostType,
    Multi,
    Biz
)

SELECT DISTINCT

    host_is_superhost,
    host_type,
    multi,
    biz

FROM Airbnb_Master;

select * from DimHost

--DimStayType

INSERT INTO DimStayType
(
    IsWeekend
)

SELECT DISTINCT

    is_weekend

FROM Airbnb_Master;

select * from DimStayType

--DimLocation

INSERT INTO DimLocation
(
    DistanceCategory,
    MetroDistanceCategory,
    Latitude,
    Longitude
)

SELECT DISTINCT

    distance_category,
    metro_distance_category,
    lat,
    lng

FROM Airbnb_Master;

SELECT *
FROM DimLocation
-----------------------------------------------------------
--fill fact table

INSERT INTO FactListings
(
    CityID,
    PropertyID,
    HostID,
    StayTypeID,
    LocationID,

    RealSum,
    PricePerPerson,
    CleanlinessRating,
    GuestSatisfactionOverall,

    Dist,
    MetroDist,

    AttrIndex,
    RestIndex
)

SELECT

    C.CityID,

    P.PropertyID,

    H.HostID,

    S.StayTypeID,

    L.LocationID,

    A.realSum,

    A.price_per_person,

    A.cleanliness_rating,

    A.guest_satisfaction_overall,

    A.dist,

    A.metro_dist,

    A.attr_index,

    A.rest_index

FROM Airbnb_Master A

INNER JOIN DimCity C

ON
A.city = C.City
AND
A.country = C.Country

INNER JOIN DimProperty P

ON
A.room_type = P.RoomType
AND
A.bedrooms = P.Bedrooms
AND
A.person_capacity = P.PersonCapacity
AND
A.accommodation_size = P.AccommodationSize
AND
A.guest_satisfaction_category = P.GuestSatisfactionCategory
AND
A.cleanliness_category = P.CleanlinessCategory

INNER JOIN DimHost H

ON
A.host_is_superhost = H.HostIsSuperhost
AND
A.host_type = H.HostType
AND
A.multi = H.Multi
AND
A.biz = H.Biz

INNER JOIN DimStayType S

ON
A.is_weekend = S.IsWeekend

INNER JOIN DimLocation L

ON A.distance_category = L.DistanceCategory
AND A.metro_distance_category = L.MetroDistanceCategory
AND ROUND(A.lat, 5) = ROUND(L.Latitude, 5)
AND ROUND(A.lng, 5) = ROUND(L.Longitude, 5)


select * from FactListings