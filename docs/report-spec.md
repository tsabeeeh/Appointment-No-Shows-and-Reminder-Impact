# Power BI build specification - appointment no-shows

Report: **Clinic operations - no-shows**. Four pages. Model: `FactAppointments`, `DimPatient`,
`DimDate`, `DimNeighbourhood`, `DimLeadTime`, plus a `Reduction` what-if table (0/5/10/20%).

## Model setup

| Item | Setting |
|---|---|
| Storage mode | Import |
| Date table | `DimDate` marked as date table on `FullDate`, related to `FactAppointments[AppointmentDateKey]` |
| Relationships | `DimPatient[PatientKey]`, `DimNeighbourhood[NeighbourhoodKey]`, `DimLeadTime[LeadTimeKey]` to `FactAppointments` |
| Page-level filter | `FactAppointments[IsValidAppointment] = 1` on pages 1-3; page 4 shows the invalid rows deliberately |
| Hide | surrogate keys |

## Page 1 - Operations summary

| # | Visual | Fields | Notes |
|---|---|---|---|
| 1.1 | Card | `Appointments`, `No Shows`, `No Show Rate` | three cards, rate to two decimals |
| 1.2 | Card | `Same Day Rate` | the comparison the reader needs next to the average |
| 1.3 | Line and column | axis appointment week, column `Appointments`, line `No Show Rate` | six weeks only: state the window in the subtitle |
| 1.4 | Text box | "20.2% of appointments are missed; same-day appointments are missed at 4.7%" | static |

## Page 2 - Lead time

| # | Visual | Fields | Notes |
|---|---|---|---|
| 2.1 | Column | axis `DimLeadTime[LeadTimeBand]`, value `No Show Rate` | sorted by `BandOrder`, never alphabetically |
| 2.2 | Column | axis lead-time band, value `Appointments` | volume context: the same-day bar is a third of the book |
| 2.3 | Scatter | x lead time days, y `No Show Rate`, size `Appointments` | shows the step change between 0 and 1-7 days |
| 2.4 | Card | `Month Ahead Rate` | the number to quote |

## Page 3 - Reminders

| # | Visual | Fields | Notes |
|---|---|---|---|
| 3.1 | Clustered bar | axis "SMS sent / no SMS", value `No Show Rate` | the confounded, pooled view - deliberately shown first |
| 3.2 | Clustered bar | axis lead-time band, legend SMS flag, value `No Show Rate` | the controlled view; this is the one to act on |
| 3.3 | Text box | the Simpson's-paradox explanation in two sentences | required: without it the page invites the wrong conclusion |
| 3.4 | Card | `SMS Uplift (pp)` for the selected band | positive pooled, negative in-band |

## Page 4 - Register controls

| # | Visual | Fields | Notes |
|---|---|---|---|
| 4.1 | Table | control name, expected, actual, status | the output of `sql/06_dq_checks.sql`, imported as a table |
| 4.2 | Card | `Invalid Row Share` | one number for "how clean is the register" |
| 4.3 | Column | axis `DimPatient[AgeBand]`, value `Invalid Rows` | where the invalid rows sit |
| 4.4 | Card | `Patients With More Than One Appointment` | expected, but must be stated |

## Standards

- Rates to two decimals; counts with thousands separators.
- The extract window (29 Apr - 8 Jun 2016) appears in every page footer.
- No trend language on six weeks of data: the subtitle says "window", not "trend".
