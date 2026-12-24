/* =============================================================================
   02 - Staging layer
   The appointment extract is loaded as text and typed once, so that a change in
   the source format shows up as a load error rather than as a wrong average.
   ============================================================================= */
USE NoShowOps;
GO

IF OBJECT_ID('dbo.stg_appointments_raw','U') IS NOT NULL DROP TABLE dbo.stg_appointments_raw;
CREATE TABLE dbo.stg_appointments_raw (
    PatientId VARCHAR(20), AppointmentID VARCHAR(20), Gender VARCHAR(5),
    ScheduledDay VARCHAR(30), AppointmentDay VARCHAR(30), Age VARCHAR(10),
    Neighbourhood VARCHAR(80), Scholarship VARCHAR(5), Hipertension VARCHAR(5),
    Diabetes VARCHAR(5), Alcoholism VARCHAR(5), Handcap VARCHAR(5),
    SMS_received VARCHAR(5), No_show VARCHAR(5)
);
GO

IF OBJECT_ID('dbo.stg_appointments','U') IS NOT NULL DROP TABLE dbo.stg_appointments;
CREATE TABLE dbo.stg_appointments (
    AppointmentId   BIGINT      NOT NULL,
    PatientId       BIGINT      NOT NULL,
    Gender          CHAR(1)     NULL,
    ScheduledAt     DATETIME2(0) NULL,
    AppointmentDate DATE        NULL,
    Age             INT         NULL,
    Neighbourhood   VARCHAR(80) NULL,
    Scholarship     BIT         NULL,
    Hypertension    BIT         NULL,
    Diabetes        BIT         NULL,
    Alcoholism      BIT         NULL,
    Handcap         INT         NULL,
    SmsReceived     BIT         NULL,
    NoShow          BIT         NULL
);
GO
