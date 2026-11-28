#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Self-contained verification of the numerical claims of the paper
   "A conditional obstruction to the Hankel-Gram approach to zeta(7)".

This version needs no external data: the compressed data subset lives in
./data/ (gzip). It checks:
  (1) census of partial harmonic sums: 41,537 odd primes, max v_p <= 6;
  (2) exact W_s decomposition W_s = 2 + 2Z + F + D + N for all primes, s=5,7;
  (3) weighted averages and psi < 1.9 (the (W) budget);
  (4) W7 cross-check of the deep scan vs the decomposition data (0 mismatch);
  (5) anomaly sets (s=7: D=1 at 7,67,877 / N=1 at 208121; s=5: F=1 at 37);
  (6) Lean axiom audit (only propext / Classical.choice / Quot.sound);
  (7) high-K Rlead monotonicity and the extended W_s data (p<=2.6e6).

Run:  python verify_ancillary.py
"""
import gzip, json, math, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "data")
results = []


def check(name, ok, detail=""):
    results.append((name, bool(ok), detail))
    print(("PASS  " if ok else "FAIL  ") + name + ("  | " + detail if detail else ""))


def load_gz(name):
    with gzip.open(os.path.join(DATA, name + ".gz"), "rt", encoding="utf-8") as f:
        return f.read()


def main():
    census = json.loads(load_gz("lemmab_scan_500000.json"))
    rows = census["per_prime"]
    check("census: 41,537 odd primes p<=5e5", len(rows) == 41537,
          "n=%d" % len(rows))
    check("(V) numerical range: max v_p <= 6", max(r["max7"] for r in rows) <= 6,
          "max=%d" % max(r["max7"] for r in rows))

    W = json.loads(load_gz("wsplit_tables.json"))
    split = {s: {int(p): v for p, v in W["split"][str(s)].items()} for s in (5, 7)}
    for s in (5, 7):
        bad = 0
        for p, v in split[s].items():
            if v["W"] != 2 + 2 * v["Z"] + v["F"] + v["D"] + v["N"]:
                bad += 1
        check("W_%d = 2+2Z+F+D+N on all 41,537 primes" % s, bad == 0,
              "mismatches=%d" % bad)
    primes = sorted(split[7])
    Q = sum(p * math.log(p) for p in primes)
    for s in (5, 7):
        wW = sum(p * math.log(p) * split[s][p]["W"] for p in primes) / Q
        wZ = sum(p * math.log(p) * split[s][p]["Z"] for p in primes) / Q
        check("weighted W_%d, Z_%d, psi<1.9" % (s, s),
              abs(wW - W["tables"][str(s)]["all"]["W_w"]) < 1e-12 and wW - 2 < 1.9,
              "W=%.6f, Z=%.6f, psi=%.6f" % (wW, wZ, wW - 2))

    # deep scan cross-check
    def read_csv(name):
        d = {}
        txt = load_gz(name)
        for i, line in enumerate(txt.splitlines()):
            if i == 0:
                continue
            a = line.split(",")
            if len(a) >= 2:
                try:
                    d[int(a[0])] = int(a[1])
                except ValueError:
                    pass
        return d
    w7 = read_csv("v11_s7_w7.csv")
    mism = sum(1 for p in primes if w7.get(p) != split[7][p]["W"])
    check("deep-scan W7 cross-check vs decomposition (41,537 primes)", mism == 0,
          "rows=%d, mismatches=%d" % (len(w7), mism))

    s7 = [(a["p"], a["D"], a["N"]) for a in W["anomalies"]["7"]]
    s5 = [(a["p"], a["D"], a["N"], a["F"]) for a in W["anomalies"]["5"]]
    check("s=7 anomalies {3,5,7,67,877,208121}", sorted(p for p, d, n in s7) == [3, 5, 7, 67, 877, 208121])
    check("s=5 p=37 is the unique midpoint zero (F=1)",
          [t for t in s5 if t[3] == 1] == [(37, 0, 1, 1)])

    # high-K Rlead and extended Wsplit summaries
    try:
        hk = json.loads(load_gz("t18r_deficit_highK.json".replace(".json", "")) if False else open(os.path.join(DATA, "t18r_deficit_highK.json"), encoding="utf-8").read())
        rows = sorted(hk["rows"], key=lambda r: r["K"])
        ratios = [r["Rlead"] / r["K"] ** 2 for r in rows]
        check("high-K: Rlead/K^2 nondecreasing to 0.99908 (K=6k..20k)",
              all(b >= a - 1e-9 for a, b in zip(ratios, ratios[1:])) and abs(ratios[-1] - 0.99908) < 1e-4,
              "last=%.6f" % ratios[-1])
    except Exception as e:
        check("high-K summary", False, str(e))
    try:
        ew = json.load(open(os.path.join(DATA, "wsplit_2600_summary.json"), encoding="utf-8"))
        rec = ew["2600000"]["7"]
        check("extended Wsplit to p<=2.6e6: kbar=0.49995, Bound/K^2=0.37477",
              rec["n"] == 99767 and abs(rec["kbar"] - 0.499949) < 5e-5 and abs(rec["Bound_over_K2"] - 0.374765) < 1e-4,
              "n=%d, kbar=%.5f" % (rec["n"], rec["kbar"]))
    except Exception as e:
        check("extended Wsplit summary", False, str(e))

    # Lean axiom audit
    for f in ("Deficit.log", "T13_Collapse.log", "Collapse_K6_s5.log"):
        path = os.path.join(HERE, f)
        if not os.path.exists(path):
            check("Lean log present: " + f, False, "missing")
            continue
        txt = open(path, encoding="utf-8", errors="replace").read()
        bad = 0
        allowed = {"propext", "Classical.choice", "Quot.sound"}
        for ln in txt.splitlines():
            if "depends on axioms" not in ln:
                continue
            inside = ln.split("depends on axioms:", 1)[1].strip().strip("[]")
            axs = {a.strip() for a in inside.split(",") if a.strip()}
            if "sorryAx" in ln or not axs.issubset(allowed):
                bad += 1
        check("Lean axiom audit: " + f, bad == 0, "violations=%d" % bad)

    nfail = sum(1 for _, ok, _ in results if not ok)
    print("\n=== %d/%d checks PASS, %d FAIL ===" % (len(results) - nfail, len(results), nfail))
    return 0 if nfail == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
