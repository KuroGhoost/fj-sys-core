import email.utils, datetime
WIB = datetime.timezone(datetime.timedelta(hours=7))
def now_wib(): return datetime.datetime.now(WIB).strftime("%m/%d/%Y %I:%M:%S %p")
def fmt_dt(r):
    if not r: return now_wib()
    s = str(r).strip()
    try: return email.utils.parsedate_to_datetime(s).astimezone(WIB).strftime("%m/%d/%Y %I:%M:%S %p")
    except Exception: pass
    try:
        dt = datetime.datetime.fromisoformat(s.replace("Z", "+00:00"))
        return dt.strftime("%m/%d/%Y") if dt.tzinfo is None else dt.astimezone(WIB).strftime("%m/%d/%Y %I:%M:%S %p")
    except Exception: return s
