import email.utils, datetime

BLN = ["", "Januari", "Februari", "Maret", "April", "Mei", "Juni",
       "Juli", "Agustus", "September", "Oktober", "November", "Desember"]
WIB = datetime.timezone(datetime.timedelta(hours=7))

def now_wib():
    d = datetime.datetime.now(WIB)
    return f"{d.day:02d} {BLN[d.month]} {d.year} {d.strftime('%H:%M')} WIB"

def fmt_dt(raw):
    if not raw:
        return now_wib()
    s = str(raw).strip()
    try:
        dt = email.utils.parsedate_to_datetime(s).astimezone(WIB)
        return f"{dt.day:02d} {BLN[dt.month]} {dt.year} {dt.strftime('%H:%M')} WIB"
    except Exception:
        pass
    try:
        dt = datetime.datetime.fromisoformat(s.replace("Z", "+00:00"))
        if dt.tzinfo is None:
            return f"{dt.day:02d} {BLN[dt.month]} {dt.year}"
        dt = dt.astimezone(WIB)
        return f"{dt.day:02d} {BLN[dt.month]} {dt.year} {dt.strftime('%H:%M')} WIB"
    except Exception:
        return s
