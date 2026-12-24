#!/usr/bin/env python3
import json, os
import pandas as pd
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "out")


def rd(n): return pd.read_csv(os.path.join(OUT, n + ".csv"))


def main():
    lt = rd("01_no_show_by_lead_time").set_index("LeadTimeBand")
    cap = rd("05_capacity_sizing"); tot = cap[cap.BandOrder == 99].iloc[0]
    sms = rd("03_sms_confounding")
    crude = sms[sms.band_order == 0].iloc[0]
    banded = sms[sms.band_order > 0]
    age = rd("02_no_show_by_age")
    nb = rd("04_neighbourhood")
    dq = rd("06_dq_checks")
    m = {
        "appointments": int(tot.appointments), "no_shows": int(tot.no_shows),
        "no_show_rate_pct": float(tot.no_show_rate_pct),
        "same_day_rate": float(lt.loc["Same day", "no_show_rate_pct"]),
        "same_day_appointments": int(lt.loc["Same day", "appointments"]),
        "month_ahead_rate": float(lt.loc["31+ days", "no_show_rate_pct"]),
        "month_ahead_appointments": int(lt.loc["31+ days", "appointments"]),
        "sms_with_pct": float(crude.no_show_with_sms_pct), "sms_without_pct": float(crude.no_show_without_sms_pct),
        "sms_banded_max_with": float(banded.no_show_with_sms_pct.max()),
        "sms_banded_max_without": float(banded.no_show_without_sms_pct.max()),
        "sms_banded_min_with": float(banded.no_show_with_sms_pct.min()),
        "sms_banded_min_without": float(banded.no_show_without_sms_pct.min()),
        "slots_5": float(tot.slots_recovered_5pct), "slots_10": float(tot.slots_recovered_10pct),
        "slots_20": float(tot.slots_recovered_20pct),
        "peak_age_band": str(age.loc[age.no_show_rate_pct.idxmax(), "AgeBand"]),
        "peak_age_rate": float(age.no_show_rate_pct.max()),
        "low_age_rate": float(age.no_show_rate_pct.min()),
        "worst_neighbourhood": str(nb.iloc[0].Neighbourhood), "worst_neighbourhood_rate": float(nb.iloc[0].no_show_rate_pct),
        "neighbourhoods": int(len(nb)),
        "dq_checks": int(len(dq)), "dq_pass": int((dq.status == "PASS").sum()),
        "dq_warn": int((dq.status == "WARN").sum()), "dq_fail": int((dq.status == "FAIL").sum()),
        "patients": 62299, "negative_ages": int(dq.set_index("check_id").loc[4, "actual"]),
        "over_110": int(dq.set_index("check_id").loc[5, "actual"]),
        "invalid_rows": int(dq.set_index("check_id").loc[11, "actual"]),
        "repeat_patients": int(dq.set_index("check_id").loc[7, "actual"]),
    }
    with open(os.path.join(OUT, "metrics.json"), "w") as f:
        json.dump(m, f, indent=2, sort_keys=True)
    print(json.dumps(m, indent=2, sort_keys=True))


if __name__ == "__main__":
    main()
