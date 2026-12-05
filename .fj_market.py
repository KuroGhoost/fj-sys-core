import sys, os; sys.path.append(os.path.expanduser("~")); from _fj_timefmt import fmt_dt, now_wib
import sys,json,urllib.request as u,urllib.parse as p,xml.etree.ElementTree as et
def news(q):
 try:
  x=u.urlopen(u.Request(f"https://news.google.com/rss/search?q={p.quote(q)}&hl=id&gl=ID&ceid=ID:id",headers={"User-Agent":"Mozilla/5.0"}),timeout=8).read()
  print(f"\033[1;35m[NEWS UPDATE // {now_wib()}]\033[0m")
  for i in et.fromstring(x).findall(".//item")[:4]:print(f"  \033[1;30m•\033[0m {i.findtext('title','').rsplit(' - ',1)[0]} \033[1;36m[{i.findtext('source','News')} | {fmt_dt(i.findtext('pubDate',''))}]\033[0m")
  print("")
 except Exception:pass
def draw(d,f):
 if not d:return
 d=d[-26:];mn,mx=min(x[2]for x in d),max(x[1]for x in d);H,W=9,len(d);g=[[" "]*W for _ in range(H)];yp=lambda x:H-1-int((x-mn)/(mx-mn+1e-9)*(H-1))
 for i,(o,h,l,c)in enumerate(d):
  k="\033[1;32m"if c>=o else"\033[1;31m";b1,b2=sorted([yp(o),yp(c)])
  for y in range(yp(h),yp(l)+1):g[y][i]=f"{k}│\033[0m"
  for y in range(b1,b2+1):g[y][i]=f"{k}{'█'if b2>b1 else'━'}\033[0m"
 print("\n".join(f"{(mx-(mx-mn)*r/(H-1)if r in(0,4,8)else 0):>{f}} │{''.join(g[r])}".replace("     0.00","         ").replace("        0","         ")for r in range(H))+"\n          └"+"─"*W+"\n")
m,s=sys.argv[1],sys.argv[2]
if m=="crypto":
 c={"btc":"bitcoin","eth":"ethereum","sol":"solana","hype":"hyperliquid","tao":"bittensor","enj":"enjincoin"}.get(s.lower(),s.lower());pr=json.loads(u.urlopen(f"https://api.coingecko.com/api/v3/simple/price?ids={c}&vs_currencies=usd,idr&include_24hr_change=true",timeout=10).read())[c];d=[x[1:]for x in json.loads(u.urlopen(f"https://api.coingecko.com/api/v3/coins/{c}/ohlc?vs_currency=usd&days=1",timeout=10).read())];g=pr["usd_24h_change"];print(f"\n\033[1;36m[CRYPTO] {c.upper()}\033[0m | ${pr['usd']:,.4f} (\033[1;3{2 if g>=0 else 1}m{g:+.2f}%\033[0m) | Rp {pr['idr']:,.0f}");draw(d,"9,.2f");news(f"{c} crypto")
else:
 t={"ihsg":"^JKSE","jkse":"^JKSE","lq45":"^JKLQ45"}.get(s.lower(),s.upper()if("."in s or s.startswith("^"))else s.upper()+".JK");j=json.loads(u.urlopen(u.Request(f"https://query1.finance.yahoo.com/v8/finance/chart/{p.quote(t)}?interval=15m&range=5d",headers={"User-Agent":"Mozilla/5.0"}),timeout=10).read())["chart"]["result"][0];mt,q=j["meta"],j["indicators"]["quote"][0];d=[(q["open"][i],q["high"][i],q["low"][i],q["close"][i])for i in range(len(q["close"]))if None not in(q["open"][i],q["high"][i],q["low"][i],q["close"][i])];pr=mt["regularMarketPrice"];pv=mt.get("chartPreviousClose")or d[0][0];g=(pr-pv)/pv*100;print(f"\n\033[1;36m[IDX] {'IHSG (^JKSE)'if t=='^JKSE'else t}\033[0m | {''if t.startswith('^')else'Rp '}{pr:,.2f} (\033[1;3{2 if g>=0 else 1}m{g:+.2f}%\033[0m)");draw(d,"9,.0f");news("IHSG bursa saham"if t=="^JKSE"else f"saham {s.upper()}")
