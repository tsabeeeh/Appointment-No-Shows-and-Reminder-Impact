# Source data

**Dataset:** Medical Appointment No Shows (Kaggle `joniarroba/noshowappointments`),
file `KaggleV2-May-2016.csv`, 10,739,535 bytes.

Pulled **2026-12-24** from a public mirror of the Kaggle release
(`https://raw.githubusercontent.com/ksatola/Medical-Appointments-No-Shows/master/noshowappointments-kagglev2-may-2016.csv`).

| Item | Value |
|---|---|
| Rows (excl. header) | 110,527 |
| Distinct patients | 62,299 |
| Appointment dates | 2016-04-29 to 2016-06-08 |
| Columns | PatientId, AppointmentID, Gender, ScheduledDay, AppointmentDay, Age, Neighbourhood, Scholarship, Hipertension, Diabetes, Alcoholism, Handcap, SMS_received, No-show |

The file is not committed: place it in `data/raw/` (or `C:\NoShow\` for the SQL Server scripts).

## Known characteristics

- `Age` contains negative values (-1) and one value of 115: kept, banded "Invalid age", excluded from
  rate measures by `IsValidAppointment`.
- `ScheduledDay` carries a timestamp and a `Z` suffix; `AppointmentDay` is date-only. Both are parsed at
  load and lead time is computed in days.
- The `No-show` header contains a hyphen; it is renamed to `No_show` in the staging table.
- Some appointments are booked on the appointment day (lead time 0) and a few carry a negative lead time;
  the negative ones are kept in their own band.
