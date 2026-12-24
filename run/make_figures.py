#!/usr/bin/env python3
import os
import pandas as pd
import matplotlib.pyplot as plt
import figstyle as fs
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT, IMG = os.path.join(ROOT, "out"), os.path.join(ROOT, "images")
SRC = "Source: Medical Appointment No Shows public dataset (110,527 appointments, 62,299 patients, Apr-Jun 2016)."


def rd(n): return pd.read_csv(os.path.join(OUT, n + ".csv"))


def fig1():
    df = rd("01_no_show_by_lead_time").sort_values("BandOrder")
    fig, ax = plt.subplots(figsize=(9.6, 4.5))
    ax.bar(df.LeadTimeBand, df.no_show_rate_pct, color=fs.BLUE, width=0.6)
    for i, (v, n) in enumerate(zip(df.no_show_rate_pct, df.appointments)):
        ax.text(i, v + 0.7, "%.1f%%" % v, ha="center", fontsize=10, color=fs.INK)
    ax.set_ylabel("No-show rate (%)"); ax.set_xlabel("Days between booking and appointment")
    ax.set_ylim(0, 40)
    fs.header(fig, "Lead time is the driver of no-shows",
              "Same-day appointments are missed 4.7% of the time; appointments booked a month ahead, 33.0%.",
              SRC)
    fs.save(fig, os.path.join(IMG, "fig1_lead_time.png"))


def fig2():
    df = rd("03_sms_confounding")
    crude = df[df.band_order == 0].iloc[0]
    bands = df[df.band_order > 0].sort_values("band_order")
    fig, (a1, a2) = plt.subplots(1, 2, figsize=(11.4, 4.4), gridspec_kw={"width_ratios": [1, 2]})
    a1.bar(["SMS sent", "No SMS"], [crude.no_show_with_sms_pct, crude.no_show_without_sms_pct],
           color=[fs.RED, fs.BLUE], width=0.55)
    for i, v in enumerate([crude.no_show_with_sms_pct, crude.no_show_without_sms_pct]):
        a1.text(i, v + 0.6, "%.1f%%" % v, ha="center", fontsize=10, color=fs.INK)
    a1.set_title("All appointments pooled", fontsize=11, loc="left")
    a1.set_ylabel("No-show rate (%)"); a1.set_ylim(0, 35)
    x = range(len(bands))
    a2.bar([i - 0.19 for i in x], bands.no_show_with_sms_pct, width=0.38, color=fs.RED, label="SMS sent")
    a2.bar([i + 0.19 for i in x], bands.no_show_without_sms_pct, width=0.38, color=fs.BLUE, label="No SMS")
    a2.set_xticks(list(x)); a2.set_xticklabels(bands.comparison, fontsize=9)
    a2.set_title("Within each lead-time band", fontsize=11, loc="left")
    a2.set_ylim(0, 45); a2.legend(loc="upper left", fontsize=8.5)
    fs.header(fig, "The SMS reminder looks harmful until lead time is held constant",
              "Pooled, patients who got a reminder miss more appointments; within every band above one day, they miss fewer.",
              SRC, top=0.73, bottom=0.18)
    fs.save(fig, os.path.join(IMG, "fig2_sms_confounding.png"))


def fig3():
    df = rd("02_no_show_by_age")
    piv = df.pivot_table(index="AgeBand", columns="welfare", values="no_show_rate_pct")
    order = ["0-12", "13-25", "26-39", "40-54", "55-69", "70+", "Invalid age"]
    piv = piv.reindex([a for a in order if a in piv.index])
    fig, ax = plt.subplots(figsize=(9.6, 4.4))
    x = range(len(piv))
    ax.bar([i - 0.19 for i in x], piv.iloc[:, 0], width=0.38, color=fs.BLUE, label=piv.columns[0])
    ax.bar([i + 0.19 for i in x], piv.iloc[:, 1], width=0.38, color=fs.TEAL, label=piv.columns[1])
    ax.set_xticks(list(x)); ax.set_xticklabels(piv.index, fontsize=9)
    ax.set_ylabel("No-show rate (%)"); ax.set_xlabel("Patient age band")
    ax.legend(loc="upper right", fontsize=8.5)
    fs.header(fig, "No-show rate by age band and welfare-programme status",
              "Teenagers and young adults miss most; patients on the welfare programme miss more at every age.",
              SRC)
    fs.save(fig, os.path.join(IMG, "fig3_age_band.png"))


def fig4():
    df = rd("04_neighbourhood").head(15).sort_values("no_show_rate_pct")
    fig, ax = plt.subplots(figsize=(9.6, 4.8))
    ax.barh(df.Neighbourhood, df.no_show_rate_pct, color=fs.BLUE, height=0.6)
    for i, (v, n) in enumerate(zip(df.no_show_rate_pct, df.appointments)):
        ax.text(v + 0.3, i, "%.1f%%  (%s appts)" % (v, "{:,}".format(int(n))), va="center", fontsize=8.5, color=fs.MUTED)
    ax.set_xlabel("No-show rate (%)")
    ax.set_xlim(0, df.no_show_rate_pct.max() * 1.45)
    fs.header(fig, "The 15 busiest neighbourhoods",
              "Volume is the filter, not the rate: a neighbourhood with four appointments cannot top this table.",
              SRC, top=0.78)
    fs.save(fig, os.path.join(IMG, "fig4_neighbourhood.png"))


def fig5():
    df = rd("05_capacity_sizing")
    tot = df[df.BandOrder == 99].iloc[0]
    bands = df[df.BandOrder != 99].sort_values("BandOrder")
    fig, ax = plt.subplots(figsize=(9.6, 4.4))
    ax.bar(bands.LeadTimeBand, bands.no_shows, color=fs.BLUE, width=0.6, label="No-shows observed")
    ax.bar(bands.LeadTimeBand, bands.slots_recovered_10pct, color=fs.AMBER, width=0.6,
           label="Slots recovered at a 10% relative reduction")
    ax.set_ylabel("Appointments")
    ax.legend(loc="upper right", fontsize=8.5)
    ax.set_title("Total no-shows %s; a 10%% reduction returns %s slots over the extract period"
                 % ("{:,}".format(int(tot.no_shows)), "{:,.0f}".format(tot.slots_recovered_10pct)),
                 fontsize=10.5, loc="left")
    fs.header(fig, "Capacity sizing: what a 10% reduction would return",
              "Arithmetic on the observed no-show count, not a forecast. A 20%% reduction would return %s slots."
              % "{:,.0f}".format(tot.slots_recovered_20pct),
              SRC, top=0.76)
    fs.save(fig, os.path.join(IMG, "fig5_capacity.png"))


if __name__ == "__main__":
    os.makedirs(IMG, exist_ok=True)
    fig1(); fig2(); fig3(); fig4(); fig5()
