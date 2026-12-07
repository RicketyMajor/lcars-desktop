"""Reference stardate (TNG era shifted: the current year + 338, so 2026 -> 2364 -> 41000).

The Rainmeter Header skin computes the same formula; compare against this when changing it.
    python tools/stardate.py   # self-check, then prints the stardate now
"""
import calendar
from datetime import datetime

SHIFT = 338


def stardate(dt):
    days = 366 if calendar.isleap(dt.year) else 365
    frac = (dt.hour * 60 + dt.minute) / 1440
    return 1000 * (dt.year + SHIFT - 2323) + 1000 * (dt.timetuple().tm_yday - 1 + frac) / days


if __name__ == "__main__":
    assert round(stardate(datetime(2026, 12, 5, 12)), 1) == 41927.4
    assert stardate(datetime(2026, 1, 1)) == 41000.0
    assert round(stardate(datetime(2028, 12, 31, 12)), 1) == 43998.6  # leap year: 366 days
    print("selftest ok")
    print(f"{stardate(datetime.now()):.1f}")
