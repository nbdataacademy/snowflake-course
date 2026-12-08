# NB Data Academy - Chapter 04 data generator (deterministic, synthetic)
# CareBridge Clinics: patients.csv (2,000) + appointments_01..05.csv (2,000 each)
import csv, random, datetime as dt
random.seed(404)
first = ["Aarav","Priya","Rohan","Ananya","Vikram","Meera","Arjun","Sara","Kabir","Isha","Liam","Olivia","Noah","Emma","Lucas","Mia","Ethan","Zara","Omar","Fatima","Chen","Mei","Diego","Lucia","Kofi","Amara","Yuki","Hana","Ivan","Elena"]
last = ["Sharma","Reddy","Iyer","Khan","Patel","Nair","Gupta","Das","Smith","Johnson","Brown","Garcia","Martinez","Lee","Wong","Okafor","Mensah","Tanaka","Sato","Petrov","Ivanova","Silva","Costa","Kim","Park","Ali","Hassan","Rossi","Muller","Novak"]
cities = ["Hyderabad","Bengaluru","Chennai","Pune","Mumbai","Delhi","Kolkata","Kochi"]
payers = ["MediSure Insurance","HealthFirst Plan","Government Scheme","Self-Pay","CareShield Insurance"]
clinics = [f"CB{c:02d}" for c in range(1,13)]
depts = {"General Medicine":40.0,"Cardiology":120.0,"Dermatology":75.0,"Orthopedics":110.0,"Pediatrics":55.0,"Radiology":150.0}
doctors = [f"DR{d:03d}" for d in range(1,61)]
pats=[]
with open("data/patients.csv","w",newline="") as f:
    w=csv.writer(f, quoting=csv.QUOTE_MINIMAL)
    w.writerow(["MRN","FULL_NAME","BIRTH_DATE","GENDER","CITY","PAYER","REGISTERED_ON"])
    for i in range(1,2001):
        mrn=f"MRN{i:06d}"
        name=f"{random.choice(last)}, {random.choice(first)}"          # quoted comma
        bd=dt.date(1940,1,1)+dt.timedelta(days=random.randint(0,30000))
        g=random.choice(["F","M","F","M","X"]) if i%97 else ""            # some empty
        city=random.choice(cities) if i%53 else ""                         # some empty
        payer=random.choice(payers) if i%41 else "NULL"                    # NULL token
        reg=dt.date(2020,1,1)+dt.timedelta(days=random.randint(0,2000))
        w.writerow([mrn,name,bd.isoformat(),g,city,payer,reg.isoformat()]); pats.append(mrn)
rows=[]
start=dt.date(2026,10,1)
for k in range(1,10001):
    d=start+dt.timedelta(days=random.randint(0,60))
    t=dt.time(random.choice(range(8,18)), random.choice([0,15,30,45]))
    clinic=random.choice(clinics); dept=random.choice(list(depts))
    r=random.random()
    status="COMPLETED" if r<0.78 else ("NO_SHOW" if r<0.90 else "CANCELLED")
    fee=depts[dept] if status=="COMPLETED" else 0.0
    notes="" if random.random()<0.7 else random.choice(["Follow-up in 2 weeks","Referred to specialist, urgent","Lab tests ordered","NULL"])
    rows.append([f"APT{k:07d}",random.choice(pats),d.isoformat(),t.strftime("%H:%M:%S"),clinic,dept,random.choice(doctors),status,f"{fee:.2f}",notes])
for p in range(5):
    with open(f"data/appointments_{p+1:02d}.csv","w",newline="") as f:
        w=csv.writer(f); w.writerow(["APPOINTMENT_ID","MRN","APPT_DATE","APPT_TIME","CLINIC_ID","DEPARTMENT","DOCTOR_ID","STATUS","FEE_USD","NOTES"])
        w.writerows(rows[p*2000:(p+1)*2000])
# expected results for the run sheet
from collections import defaultdict
agg=defaultdict(lambda:[0,0,0.0])
for r in rows:
    a=agg[r[4]]; a[0]+=1; a[1]+= r[7]=="NO_SHOW"; a[2]+=float(r[8])
print("clinic,appointments,no_shows,no_show_pct,revenue")
for c in sorted(agg): a=agg[c]; print(f"{c},{a[0]},{a[1]},{round(100*a[1]/a[0],1)},{a[2]:.2f}")
tot=[sum(agg[c][i] for c in agg) for i in range(3)]
print("TOTAL",tot[0],tot[1],round(100*tot[1]/tot[0],1),f"{tot[2]:.2f}")
print("null payers", sum(1 for i in range(1,2001) if i%41==0), "empty city", sum(1 for i in range(1,2001) if i%53==0), "empty gender", sum(1 for i in range(1,2001) if i%97==0))
