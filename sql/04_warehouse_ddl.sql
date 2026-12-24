/* =============================================================================
   04 - Warehouse layer
   Grain: FactAppointments is one row per appointment.
   DimDate, DimPatient (age band, gender), DimNeighbourhood, DimLeadTime.
   ============================================================================= */
USE NoShowOps;
GO
IF OBJECT_ID('dbo.DimDate','U') IS NOT NULL DROP TABLE dbo.DimDate;
CREATE TABLE dbo.DimDate (
    DateKey INT NOT NULL PRIMARY KEY, FullDate DATE NOT NULL, [Year] INT NOT NULL,
    [Month] INT NOT NULL, DayOfMonth INT NOT NULL, YearMonth CHAR(7) NOT NULL,
    WeekdayName VARCHAR(12) NOT NULL, IsWeekend BIT NOT NULL
);
GO
IF OBJECT_ID('dbo.DimPatient','U') IS NOT NULL DROP TABLE dbo.DimPatient;
CREATE TABLE dbo.DimPatient (
    PatientKey BIGINT NOT NULL PRIMARY KEY, PatientId BIGINT NOT NULL, Gender CHAR(1) NULL,
    AgeYears INT NULL, AgeBand VARCHAR(15) NULL, HasChronicCondition BIT NULL,
    OnWelfareProgram BIT NULL, AppointmentsInExtract INT NULL
);
GO
IF OBJECT_ID('dbo.DimNeighbourhood','U') IS NOT NULL DROP TABLE dbo.DimNeighbourhood;
CREATE TABLE dbo.DimNeighbourhood (
    NeighbourhoodKey INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Neighbourhood VARCHAR(80) NOT NULL, AppointmentsInExtract INT NULL
);
GO
IF OBJECT_ID('dbo.DimLeadTime','U') IS NOT NULL DROP TABLE dbo.DimLeadTime;
CREATE TABLE dbo.DimLeadTime (
    LeadTimeKey INT NOT NULL PRIMARY KEY, LeadTimeBand VARCHAR(20) NOT NULL, BandOrder INT NOT NULL
);
GO
IF OBJECT_ID('dbo.FactAppointments','U') IS NOT NULL DROP TABLE dbo.FactAppointments;
CREATE TABLE dbo.FactAppointments (
    AppointmentKey BIGINT NOT NULL PRIMARY KEY, PatientKey BIGINT NULL,
    NeighbourhoodKey INT NULL, ScheduledDateKey INT NULL, AppointmentDateKey INT NULL,
    LeadTimeKey INT NULL, LeadTimeDays INT NULL, AgeBand VARCHAR(15) NULL,
    Gender CHAR(1) NULL, SmsReceived BIT NULL, Scholarship BIT NULL,
    ChronicConditions INT NULL, NoShow BIT NULL, IsValidAppointment BIT NULL
);
GO
