# NB Data Academy - Chapter 01 dataset generator (deterministic, synthetic)
# NeuroNest AI - model inference log
import csv, datetime as dt
models = [("nn-chat","v3.2","Customer support chatbot","A100"),
          ("nn-vision","v1.4","Medical image triage","H100"),
          ("nn-fraud","v2.0","Card fraud scoring","T4"),
          ("nn-translate","v1.1","Document translation","L4")]
regions = ["ap-south-1","us-east-1","eu-west-1"]
status_cycle = ["SUCCESS"]*5 + ["TIMEOUT","SUCCESS","SUCCESS","ERROR","SUCCESS","BLOCKED_BY_GUARDRAIL","SUCCESS"]
price_per_1k = {"nn-chat":0.0020,"nn-vision":0.0060,"nn-fraud":0.0004,"nn-translate":0.0010}
base = dt.datetime(2026,12,1,9,0,0)
rows=[]
for i in range(24):
    m,v,uc,gpu = models[i%4]
    st = status_cycle[i%len(status_cycle)]
    inp = 120 + (i*137)%900
    out = 0 if st in ("TIMEOUT","ERROR","BLOCKED_BY_GUARDRAIL") else 40 + (i*89)%600
    lat = {"nn-chat":420,"nn-vision":1150,"nn-fraud":35,"nn-translate":610}[m] + (i*53)%400
    if st=="TIMEOUT": lat = 30000
    cost = round((inp+out)/1000*price_per_1k[m],6)
    fb = ["UP","DOWN",""][i%3] if m=="nn-chat" and st=="SUCCESS" else ""
    ts = base + dt.timedelta(minutes=17*i)
    rows.append([f"INF-{1001+i}", ts.strftime("%Y-%m-%d %H:%M:%S"), m, v, uc, regions[i%3], inp, out, lat, gpu, st, f"{cost:.6f}", fb])
hdr=["INFERENCE_ID","REQUEST_TS","MODEL_NAME","MODEL_VERSION","USE_CASE","CLIENT_REGION","INPUT_TOKENS","OUTPUT_TOKENS","LATENCY_MS","GPU_TYPE","STATUS","COST_USD","USER_FEEDBACK"]
with open("ch01_ai_model_inference_log.csv","w",newline="") as f:
    w=csv.writer(f); w.writerow(hdr); w.writerows(rows)
# SQL insert block
def q(x): return "NULL" if x=="" else ("'"+str(x)+"'")
lines=[]
for r in rows:
    vals=[q(r[0]),f"'{r[1]}'",q(r[2]),q(r[3]),q(r[4]),q(r[5]),str(r[6]),str(r[7]),str(r[8]),q(r[9]),q(r[10]),r[11],q(r[12])]
    lines.append("  ("+", ".join(vals)+")")
open("insert_block.sql","w").write(",\n".join(lines)+";\n")
print(len(rows))
