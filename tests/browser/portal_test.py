import json, re, uuid, base64, subprocess, time, sys, os
# Run from anywhere: python3 tests/browser/portal_test.py   (needs `npm run build` first, playwright and google-chrome)
DIST=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','dist')
from urllib.parse import urlparse, parse_qs
from playwright.sync_api import sync_playwright

SB='https://qzcherrtnklpjgedwmmn.supabase.co'
store={'candidates':[],'applications':[],'profiles':[{'id':'u-cand','email':'cand@x.com','role':'employer'},{'id':'u-emp','email':'emp@x.com','role':'employer'},{'id':'u-adm','email':'adm@x.com','role':'admin'}],'organizations':[],'vacancies':[]}
CORS={'access-control-allow-origin':'*','access-control-allow-headers':'*','access-control-allow-methods':'*','access-control-expose-headers':'*'}

def match(row,q):
    for k,v in q.items():
        v=v[0]
        if k in ('select','order','limit'): continue
        if v.startswith('eq.'):
            if str(row.get(k))!=v[3:]: return False
        elif v.startswith('in.('):
            if str(row.get(k)) not in v[4:-1].split(','): return False
    return True

def handler(route):
    req=route.request; u=urlparse(req.url)
    if req.method=='OPTIONS': return route.fulfill(status=204,headers=CORS)
    if u.path.startswith('/storage/v1/'):
        if '/sign/' in u.path: return route.fulfill(status=200,headers={**CORS,'content-type':'application/json'},body=json.dumps({'signedURL':'/object/sign/x?token=t'}))
        return route.fulfill(status=200,headers={**CORS,'content-type':'application/json'},body=json.dumps({'Key':'candidate-cvs/x','Id':'1'}))
    if not u.path.startswith('/rest/v1/'):
        return route.fulfill(status=404,headers=CORS,body='{}')
    if '/rpc/' in u.path:
        fn=u.path.split('/')[-1]; b=json.loads(req.post_data or '{}')
        for a in store['applications']:
            if a['id']==b.get('p_id'):
                if fn=='withdraw_application': a['stage']='withdrawn'
                if fn=='employer_decide' and a['stage'] in ('shortlisted','interview','offer','placed'): a['employer_decision']=b['p_decision']; a['employer_note']=b['p_note']
        return route.fulfill(status=204,headers=CORS)
    table=u.path.split('/')[-1]; q=parse_qs(u.query)
    single='vnd.pgrst.object' in (req.headers.get('accept') or '')
    def out(rows,status=200):
        body=json.dumps(rows[0] if single and rows else (None if single else rows))
        if single and not rows: return route.fulfill(status=406 if req.method!='GET' else 200,headers={**CORS,'content-type':'application/json'},body='null' if req.method=='GET' else json.dumps({'message':'no rows'}))
        route.fulfill(status=status,headers={**CORS,'content-type':'application/json'},body=body)
    if table=='public_vacancies':
        rows=[]
        for v in store['vacancies']:
            if v['status']=='approved' and v['visibility']=='public':
                o=next(o for o in store['organizations'] if o['id']==v['org_id'])
                rows.append({**v,'org_name':o['name'],'org_country':o['country']})
        return out([r for r in rows if match(r,q)])
    if table=='my_applications':
        me=next((c for c in store['candidates'] if c['user_id']==CUR['uid']),None)
        rows=[]
        for a in store['applications']:
            if me and a['candidate_id']==me['id']:
                v=next(v for v in store['vacancies'] if v['id']==a['vacancy_id']); o=next(o for o in store['organizations'] if o['id']==v['org_id'])
                rows.append({'id':a['id'],'stage':a['stage'],'created_at':a['created_at'],'title':v['title'],'org_name':o['name'],'country':v['country']})
        return out(rows)
    if table=='employer_applications':
        rows=[]
        for a in store['applications']:
            v=next(v for v in store['vacancies'] if v['id']==a['vacancy_id']); o=next(o for o in store['organizations'] if o['id']==v['org_id'])
            if o['owner_id']==CUR['uid'] and a['stage'] in ('shortlisted','interview','offer','placed'):
                c=next(c for c in store['candidates'] if c['id']==a['candidate_id'])
                rows.append({'application_id':a['id'],'vacancy_id':a['vacancy_id'],'stage':a['stage'],'employer_decision':a.get('employer_decision'),'employer_note':a.get('employer_note'),'full_name':c['full_name'],'current_city':c.get('current_city'),'experience_years':c.get('experience_years'),'skills':c.get('skills'),'languages':c.get('languages'),'has_certificate':c.get('has_certificate'),'cv_path':c.get('cv_path') if c.get('cv_share_consent') else None})
        return out([r for r in rows if match(r,q)])
    if req.method=='GET':
        rows=[r for r in store[table] if match(r,q)]
        if table=='applications' and 'candidates(' in (q.get('select',[''])[0]):
            rows=[{**r,'candidates':next(c for c in store['candidates'] if c['id']==r['candidate_id']),'vacancies':{**next(v for v in store['vacancies'] if v['id']==r['vacancy_id']),'organizations':next(o for o in store['organizations'] if o['id']==next(v for v in store['vacancies'] if v['id']==r['vacancy_id'])['org_id'])}} for r in rows]
        if table=='vacancies' and 'organizations(' in (q.get('select',[''])[0]):
            rows=[{**r,'organizations':next((o for o in store['organizations'] if o['id']==r['org_id']),None)} for r in rows]
        return out(rows)
    if req.method=='POST':
        body=json.loads(req.post_data); body=body if isinstance(body,list) else [body]
        res=[]
        for b in body:
            r={'id':str(uuid.uuid4()),'created_at':'2026-12-10','updated_at':'2026-12-10',**b}
            if table=='organizations': r['status']='pending'; r['admin_note']=None
            if table=='vacancies': r['visibility']='private'; r.setdefault('admin_note',None)
            if table=='applications':
                if any(a['vacancy_id']==b['vacancy_id'] and a['candidate_id']==b['candidate_id'] for a in store['applications']):
                    return route.fulfill(status=409,headers={**CORS,'content-type':'application/json'},body=json.dumps({'code':'23505','message':'duplicate key value'}))
                r['stage']='applied'
            store[table].append(r); res.append(r)
        return out(res,201)
    if req.method=='PATCH':
        body=json.loads(req.post_data); res=[]
        for r in store[table]:
            if match(r,q):
                if table=='vacancies' and CUR['role']!='admin': body={k:v for k,v in body.items() if k not in ('visibility','admin_note')}
                r.update(body); res.append(r)
        return out(res)
    if req.method=='DELETE':
        store[table]=[r for r in store[table] if not match(r,q)]
        return route.fulfill(status=204,headers=CORS)
    route.fulfill(status=405,headers=CORS)

CUR={'role':'employer','uid':'u-emp'}
def jwt(uid): 
    b=lambda d: base64.urlsafe_b64encode(json.dumps(d).encode()).decode().rstrip('=')
    return f"{b({'alg':'HS256'})}.{b({'sub':uid,'exp':9999999999,'role':'authenticated'})}.sig"
def session(uid,email):
    return json.dumps({'access_token':jwt(uid),'refresh_token':'r','token_type':'bearer','expires_in':99999,'expires_at':9999999999,'user':{'id':uid,'aud':'authenticated','email':email,'app_metadata':{},'user_metadata':{},'created_at':'2026-01-01'}})
KEY='sb-qzcherrtnklpjgedwmmn-auth-token'
BASE='http://localhost:4321'
fails=[]
def check(name,cond):
    print(('PASS ' if cond else 'FAIL ')+name)
    if not cond: fails.append(name)

srv=subprocess.Popen(['python3','-m','http.server','4321','--directory',DIST],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
time.sleep(1)
try:
  with sync_playwright() as p:
    br=p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--no-sandbox'])
    ctx=br.new_context(); pg=ctx.new_page()
    errs=[]; pg.on('pageerror',lambda e: errs.append(str(e))); pg.on('dialog',lambda d: d.accept('Please add the registration number.' ))
    ctx.route(SB+'/**',handler)
    def login(uid,email,role):
        CUR['role']=role; CUR['uid']=uid
        pg.goto(BASE+'/portal/'); pg.evaluate(f"localStorage.setItem('{KEY}', {json.dumps(session(uid,email))})")
    # employer: org
    login('u-emp','emp@x.com','employer')
    pg.goto(BASE+'/portal/employer/'); pg.wait_for_selector('#main:not([hidden])')
    pg.fill('[name=name]','Sofia Care <b>Home</b>'); pg.select_option('[name=country]','Bulgaria'); pg.fill('[name=contact_name]','Ivan'); pg.fill('[name=contact_phone]','+359123'); pg.fill('[name=registration_no]','BG123')
    pg.click('#orgform button[type=submit]'); pg.wait_for_selector('text=Saved.')
    check('org saved pending',len(store['organizations'])==1 and store['organizations'][0]['status']=='pending')
    # admin verifies
    login('u-adm','adm@x.com','admin')
    pg.goto(BASE+'/portal/admin/'); pg.wait_for_selector('#main:not([hidden])')
    pg.click('[data-tab=org]'); pg.wait_for_selector('[data-verify]'); pg.click('[data-verify]'); pg.wait_for_timeout(800)
    check('org verified',store['organizations'][0]['status']=='verified')
    check('org name escaped in admin', pg.locator('#list b').count()==0)
    # employer posts vacancy
    login('u-emp','emp@x.com','employer')
    pg.goto(BASE+'/portal/employer/vacancy/'); pg.wait_for_selector('#vf:not([hidden])')
    pg.fill('[name=title]','Care assistant <img src=x onerror=window.__xss=1>'); pg.fill('[name=openings]','3'); pg.select_option('[name=country]','Bulgaria'); pg.click('#next')
    pg.fill('textarea[name=description]','Look after elderly residents.'); pg.fill('[name=responsibilities]','Washing\nFeeding'); pg.click('#next'); pg.fill('[name=skills]','Kind'); pg.fill('.l-name','English'); pg.click('#next')
    pg.fill('[name=currency]','EUR'); pg.fill('[name=salary_min]','900'); pg.select_option('[name=requested_visibility]','public')
    pg.click('#submit'); pg.wait_for_selector('text=Please tick'); check('fee declaration required on submit',len(store['vacancies'])==0)
    pg.check('[name=no_fee_declaration]'); pg.click('#submit'); pg.wait_for_selector('text=Submitted.')
    v=store['vacancies'][0]
    check('vacancy pending_review and private',v['status']=='pending_review' and v['visibility']=='private')
    check('languages saved',v['languages'][0]['name']=='English')
    # admin approves public
    login('u-adm','adm@x.com','admin')
    pg.goto(BASE+'/portal/admin/'); pg.wait_for_selector('[data-approve]')
    check('admin text escaped',pg.evaluate('window.__xss')!=1 and pg.locator('#list img').count()==0)
    pg.select_option('[data-vis]','public'); pg.click('[data-approve]'); pg.wait_for_timeout(1500)
    print('DBG',store['vacancies'][0]['status'],store['vacancies'][0]['visibility'])
    check('approved public',store['vacancies'][0]['status']=='approved' and store['vacancies'][0]['visibility']=='public')
    # public
    pg.goto(BASE+'/vacancies/'); pg.wait_for_selector('#list a.card')
    check('public list shows vacancy',pg.locator('#list a.card').count()==1 and pg.locator('#list img').count()==0)
    pg.fill('#q','zzz-nomatch'); pg.wait_for_selector('text=No vacancies match'); check('search filters list',pg.locator('#list a.card').count()==0)
    pg.fill('#q',''); pg.select_option('#fc','Bulgaria'); check('country filter keeps match',pg.locator('#list a.card').count()==1); pg.select_option('#fc','')
    pg.click('#list a.card'); pg.wait_for_selector('#v h2')
    check('detail renders and no xss',pg.evaluate('window.__xss')!=1 and 'Look after elderly' in pg.inner_text('#v'))
    pg.screenshot(path='/tmp/detail.png',full_page=True)

    # ---- candidate applications ----
    vid=store['vacancies'][0]['id']; store['vacancies'][0]['visibility']='public'
    open('/tmp/cv.pdf','wb').write(b'%PDF-1.4 test')
    login('u-cand','cand@x.com','employer')
    pg.goto(BASE+f'/apply/?vacancy={vid}'); pg.wait_for_selector('#pf:not([hidden])')
    check('apply page names vacancy','Care assistant' in pg.inner_text('#vac'))
    pg.fill('[name=full_name]','Sita <i>Rai</i>'); pg.fill('[name=phone]','9800000000'); pg.fill('[name=skills]','elderly care'); pg.fill('[name=experience_years]','3'); pg.fill('[name=languages]','English (basic)')
    check('profile bar updates',int(re.search(r'(\d+)%',pg.inner_text('#pct')).group(1))>=60)
    pg.check('[name=cv_share_consent]')
    pg.set_input_files('[name=cv]','/tmp/cv.pdf')
    pg.click('#go'); pg.wait_for_timeout(500)
    check('consent required (no submit without it)',len(store['applications'])==0)
    pg.check('[name=share_consent]'); pg.click('#go'); pg.wait_for_url('**/my-applications/',timeout=8000)
    check('application stored as applied',len(store['applications'])==1 and store['applications'][0]['stage']=='applied')
    check('candidate saved with cv_path',store['candidates'][0].get('cv_path') is not None)
    pg.wait_for_selector('#list .card'); check('my applications shows status and tracker','Application received' in pg.inner_text('#list') and pg.locator('#list ol li').count()==6)
    pg.goto(BASE+f'/apply/?vacancy={vid}'); pg.wait_for_selector('#pf:not([hidden])'); pg.check('[name=share_consent]'); pg.click('#go'); pg.wait_for_selector('text=already applied')
    check('duplicate apply rejected',len(store['applications'])==1)
    # admin shortlists
    login('u-adm','adm@x.com','admin')
    pg.goto(BASE+'/portal/admin/'); pg.wait_for_selector('#main:not([hidden])'); pg.click('[data-tab=apps]'); pg.wait_for_selector('[data-stage]')
    check('admin sees candidate, name escaped','Sita' in pg.inner_text('#list') and pg.locator('#list i').count()==0)
    pg.select_option('[data-stage]','shortlisted'); pg.fill('[data-note]','strong candidate'); pg.click('[data-save]'); pg.wait_for_timeout(900)
    check('admin shortlisted with note',store['applications'][0]['stage']=='shortlisted' and store['applications'][0].get('internal_note')=='strong candidate')
    # employer sees shortlisted, no contact info
    login('u-emp','emp@x.com','employer')
    pg.goto(BASE+'/portal/employer/'); pg.wait_for_selector('[data-cands]'); pg.click('[data-cands]'); pg.wait_for_selector('[data-dec=interested]')
    txt=pg.inner_text('#vaclist')
    check('employer sees View CV button when candidate consented',pg.locator('[data-cv]').count()==1)
    check('employer sees profile but not phone',('Sita' in txt) and ('9800000000' not in txt))
    pg.click('[data-dec=interested]'); pg.wait_for_timeout(900)
    check('employer decision saved',store['applications'][0].get('employer_decision')=='interested')
    # candidate withdraws
    login('u-cand','cand@x.com','employer')
    pg.goto(BASE+'/my-applications/'); pg.wait_for_selector('[data-w]'); pg.click('[data-w]'); pg.wait_for_timeout(900)
    pg.goto(BASE+'/my-applications/'); pg.wait_for_selector('#list .card'); 
    check('withdraw works',store['applications'][0]['stage']=='withdrawn')
    store['vacancies'][0]['visibility']='public'
    # not-public hidden
    store['vacancies'][0]['visibility']='private'; pg.goto(BASE+'/vacancies/'); pg.wait_for_selector('text=No public vacancies')
    check('private vacancy hidden',True)
    # employer non-admin on admin page
    login('u-emp','emp@x.com','employer'); pg.goto(BASE+'/portal/admin/'); pg.wait_for_selector('text=This area is for the Aama Care team.')
    check('employer blocked from admin ui',True)
    # not logged in redirect
    pg.evaluate(f"localStorage.removeItem('{KEY}')"); pg.goto(BASE+'/portal/employer/'); pg.wait_for_url('**/portal/',timeout=5000)
    check('logged-out redirect',True)
    check('no page errors',not errs)
    if errs: print(errs)
    br.close()
finally:
    srv.terminate()
print('FAILS',fails); sys.exit(1 if fails else 0)
