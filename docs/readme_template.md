# Appointment no-shows: lead time, reminders and a register that can be trusted

**{no_show_rate_pct:.1f}% of {appointments:,} appointments were missed. The driver is how far ahead they were booked, not who booked them.**

SQL Server 2022 · T-SQL · star schema · data-quality controls · Power BI specification · DAX

> **Portfolio project on public data.** Not client work and not employment history. Built on the public
> Medical Appointment No Shows dataset (Brazil, 2016).

---

## The ask

> **From:** Director of Clinic Operations
> **Subject:** 20% of our slots are wasted and nobody agrees why
>
> The scheduling team says patients forget. The reminder vendor says send more texts. I want the
> no-show rate by how far ahead the appointment was booked, by age and by neighbourhood, an honest read
> on whether the SMS reminders are working, and a sizing of what a real improvement would return in
> slots. And before any of it, tell me whether I can trust the register itself.

## Headline findings

| # | Finding | Number |
|---|---|---|
| 1 | Appointments in the extract | {appointments:,} |
| 2 | No-shows | {no_shows:,} ({no_show_rate_pct:.2f}%) |
| 3 | No-show rate for same-day appointments | {same_day_rate:.2f}% ({same_day_appointments:,} appointments) |
| 4 | No-show rate for appointments booked 31+ days ahead | {month_ahead_rate:.2f}% ({month_ahead_appointments:,} appointments) |
| 5 | Pooled no-show rate with an SMS reminder versus without | {sms_with_pct:.2f}% versus {sms_without_pct:.2f}% |
| 6 | Same comparison in the 31+ day band | {sms_banded_max_with:.2f}% versus {sms_banded_max_without:.2f}% |
| 7 | Peak age band | {peak_age_band} at {peak_age_rate:.2f}% |
| 8 | Slots returned by a 10% relative reduction | {slots_10:,.0f} appointments over the period |

**The finding that changes the conversation.** Booked a month ahead, a patient misses one appointment
in three; booked the same day, one in twenty. The reminder programme looks *harmful* when you pool the
data ({sms_with_pct:.1f}% no-show with an SMS versus {sms_without_pct:.1f}% without), because reminders
were sent to the appointments booked furthest ahead, which are also the appointments most likely to be
missed. Hold lead time constant and the sign flips: in the 31+ day band, {sms_banded_max_with:.1f}% with
a reminder against {sms_banded_max_without:.1f}% without. The lever is the booking window and the
reminder cadence, not the reminder itself.

## The data

| Item | Detail |
|---|---|
| Dataset | Medical Appointment No Shows (Kaggle `joniarroba/noshowappointments`), file `KaggleV2-May-2016.csv` |
| Rows | 110,527 appointments, {patients:,} patients |
| Period | appointments 2016-04-29 to 2016-06-08 (six weeks) |
| Date pulled | 2026-12-24 |
| Grain | one row per appointment |

## Model

```
DimDate ──┐  DimPatient ──┐  DimNeighbourhood ──┐  DimLeadTime ──┐
          └───────────────┴─────────────────────┴────────────────┴── FactAppointments (one row per appointment)
```

Definitions:

- **No-show** = the `No-show` flag is `Yes` in the source, kept as a bit and never inferred.
- **Lead time** = days between the booking date and the appointment date. Negative lead times (booked
  after the appointment date) are kept in a separate band rather than dropped, so the control count is
  visible.
- **Valid appointment** = non-negative lead time, an appointment date, and an age between 0 and 110.
  Invalid rows stay in the fact table and are excluded from rate measures only.

## Register controls

This is the part a clinic actually needs before any analysis. {dq_checks} controls in
`sql/06_dq_checks.sql`: {dq_pass} PASS, {dq_warn} WARN, {dq_fail} FAIL at this run.

| Control | Result | Treatment |
|---|---|---|
| Rows in source extract | 110,527 | reconciled against the file |
| Duplicate appointment ids | none | appointment id is the fact key |
| Negative patient ages | {negative_ages} | banded "Invalid age", excluded from rate measures |
| Ages above 110 | {over_110} | same treatment |
| Appointments outside the extract window | none | checked against DimDate |
| Patients with more than one appointment | {repeat_patients:,} | expected; the patient dimension carries the count |
| Rows flagged invalid | {invalid_rows} | excluded from rate measures, kept in the fact |
| Fact rows versus staged rows | matched | reconciliation control |

## Findings

### 1. Lead time

![Lead time](images/fig1_lead_time.png)

### 2. The SMS reminder, pooled and controlled

![SMS confounding](images/fig2_sms_confounding.png)

### 3. Age and welfare-programme status

![Age band](images/fig3_age_band.png)

### 4. Neighbourhood

![Neighbourhood](images/fig4_neighbourhood.png)

### 5. Capacity sizing

![Capacity](images/fig5_capacity.png)

The sizing is arithmetic on the observed no-show count, not a forecast: a 5% relative reduction returns
{slots_5:,.0f} slots over the period, 10% returns {slots_10:,.0f}, 20% returns {slots_20:,.0f}. Whether a
change of that size is achievable is a question for the clinic, not for the data.

## The decision this drives

- **Shorten the booking window where the clinical pathway allows it.** Same-day appointments are missed
  at a fifth of the rate of month-ahead appointments; the same slot, booked later, is a different risk.
- **Target reminders at long-lead appointments** rather than across the board, and measure the effect
  within lead-time bands, not pooled.
- **Ring-fence capacity for the age bands with the highest rates** ({peak_age_band}, {peak_age_rate:.1f}%).
- **Publish the register controls with the pack.** A no-show rate computed on a register with invalid ages
  and impossible dates is a number waiting to be challenged.

## Report and dashboard

`docs/report-spec.md` specifies the four-page Power BI report (operations summary, lead time, reminders,
register controls), visual by visual. `dax/measures.dax` holds the measures with definitions.

## Repository layout

```
sql/01..06       database, staging, load, typing, warehouse DDL, ETL, register controls
sql/analysis/    lead time, age band, SMS confounding, neighbourhood, capacity sizing
dax/             measures with definitions
docs/            report specification, parity notes
run/             portable harness (build, run, figures, metrics, README)
out/             query results and metrics.json
images/          preview figures
data/README.md   source, files, known characteristics
```

## Reproducing it

SQL Server: run `sql/01`, `02`, `03`, `03b`, `04`, `05`, then `06` and `sql/analysis/`.
Without SQL Server: `python3 run/build_model.py --data ./data/raw/KaggleV2-May-2016.csv`, then
`run_analysis.py`, `metrics.py`, `make_figures.py`, `build_readme.py`.

## Limits

- **Six weeks of appointments.** Seasonality cannot be assessed and a monthly trend would be noise.
- **No clinical or staffing data.** Nothing here explains *why* a patient misses; the analysis stops at
  the operational correlates.
- **One reminder flag.** The extract does not say when the reminder was sent, so the controlled comparison
  is by lead-time band, not a randomised comparison.
- **Welfare-programme status is a source flag**, not a verified enrolment.
