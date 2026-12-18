# Açık Kuran MCP dan arab matnini yuklab oladi (faqat arabcha, tarjimasiz). Natija joriy papkaga yoziladi.
# DIQQAT: natijani loyihaga qo'shish foydalanuvchi tasdig'idan keyin (design/12-QURON-MANBA-HISOBOTI.md).
import json, urllib.request, time
URL='https://mcp.acikkuran.com'
H={'Content-Type':'application/json','Accept':'application/json,text/event-stream'}
def rpc(method, params=None, i=[0]):
    i[0]+=1
    b=json.dumps({'jsonrpc':'2.0','id':i[0],'method':method,'params':params or {}}).encode()
    for _ in range(5):
        try:
            return json.load(urllib.request.urlopen(urllib.request.Request(URL,b,H),timeout=60))
        except Exception as e:
            time.sleep(5)
    raise SystemExit('fail')
def call(name,args):
    r=rpc('tools/call',{'name':name,'arguments':args})
    return json.loads(r['result']['content'][0]['text'])
surahs=call('list_surahs',{})
json.dump(surahs,open('surahs.json','w'),ensure_ascii=False)
print(type(surahs), str(surahs)[:300])
out={}
for s in surahs:
    n=s['number']; vs=[]; frm=1
    while frm<=s['verse_count']:
        r=call('get_surah',{'surah':n,'from_verse':frm,'include_arabic':True})
        if n==1 and frm==1: print(json.dumps(r,ensure_ascii=False)[:600])
        for v in r['verses']:
            vs.append({'n':v['verse'] if 'verse' in v else v.get('number'),'ar':v.get('arabic')})
        nxt=r.get('next_from_verse')
        if not nxt: break
        frm=nxt
    out[n]=vs
    time.sleep(0.6)
json.dump(out,open('arabic.json','w'),ensure_ascii=False)
print('done',sum(len(v) for v in out.values()))
