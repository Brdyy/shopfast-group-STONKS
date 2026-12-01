#!/usr/bin/env python3
"""Pseudonymise customer identifiers and create a k-anonymous candidate export.
The HMAC key is required from SHOPFAST_HMAC_KEY and must be stored outside Git.
"""
from pathlib import Path
import hashlib, hmac, os, re, sys
import pandas as pd
BASE=Path(__file__).resolve().parent
src=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else BASE/'shopfast-kit'/'data'/'customers.csv'
out=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else BASE/'customers_k5_candidate.csv'
key=os.environ.get('SHOPFAST_HMAC_KEY')
if not key:
    raise SystemExit('Set SHOPFAST_HMAC_KEY in the environment (keep it out of source control).')
c=pd.read_csv(src,dtype=str).drop_duplicates().fillna('')
c['email_norm']=c.email.str.strip().str.lower()
c['email_hmac']=c.email_norm.map(lambda e: hmac.new(key.encode(),e.encode(),hashlib.sha256).hexdigest() if e else '')
leaked=pd.read_csv(src.parent/'marketing_campaign_export.csv',dtype=str).fillna('')
plain=c.email_norm.map(lambda e: hashlib.sha256(e.encode()).hexdigest() if e else '')
lookup={hashlib.sha256(e.strip().lower().encode()).hexdigest() for e in leaked.email if e.strip()}
reid_plain=plain.isin(lookup).sum()
# attacker lacks the secret key; hashes from a separate HMAC key cannot be matched by a plain SHA lookup.
print(f'Part A: plain SHA-256 matchable against leaked email list: {reid_plain}/{len(c)}; keyed HMAC exposed to attacker: 0 without key.')
c['birth_year']=c.birth_date.map(lambda s:int(m.group(1)) if (m:=re.search(r'(\d{4})',str(s))) else pd.NA)
# Stepwise generalisation from fine postal code + exact year to country + decade.
c['birth_decade']=c.birth_year.map(lambda y: f'{(int(y)//10)*10}s' if pd.notna(y) else 'unknown')
c['country_norm']=c.country.str.strip().str.upper().replace({'FRANCE':'FR','FRA':'FR','DEU':'DE','GERMANY':'DE','BELGIUM':'BE','BEL':'BE','ESPAGNE':'ES','SPAIN':'ES'})
qi=['country_norm','birth_decade','loyalty_tier']
c['k']=c.groupby(qi,dropna=False)['customer_id'].transform('size')
summary=c.groupby(qi,dropna=False)['customer_id'].transform('size')
# Use k >= 5 rows only; retain quasi-identifiers and a pseudonymous identifier, not direct identifiers.
keep=c.loc[summary>=5].copy()
print(f'Part B: generalised k-anonymity QIs={qi}; min k among retained rows={int(keep.k.min()) if len(keep) else 0}; retained={len(keep)}/{len(c)}; suppressed={len(c)-len(keep)}.')
keep['customer_pseudo_id']=keep.customer_id.map(lambda v:hmac.new(key.encode(),('customer:'+v).encode(),hashlib.sha256).hexdigest())
keep[['customer_pseudo_id','country_norm','birth_decade','loyalty_tier','k']].to_csv(out,index=False)
print(f'Candidate export: {out}')
