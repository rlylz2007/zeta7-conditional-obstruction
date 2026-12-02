#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Verify the numerical tables and the reflection identities of the paper
"Reflection towers and the p-adic zero set of partial harmonic sums".

Run from this directory:  python verify_numbers.py
"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "data")
results = []


def check(name, ok, detail=""):
    results.append((name, bool(ok), detail))
    print(("PASS  " if ok else "FAIL  ") + name + ("  | " + detail if detail else ""))


def primes_upto(n):
    s = bytearray([1]) * (n + 1)
    s[0:2] = b"\x00\x00"
    for i in range(2, int(n ** 0.5) + 1):
        if s[i]:
            s[i * i::i] = b"\x00" * (((n - i * i) // i) + 1)
    return [i for i in range(2, n + 1) if s[i]]


def main():
    wfull = json.load(open(os.path.join(DATA, "W_full_1e7_wbar_2026-11-18.json"), encoding="utf-8"))
    q11 = json.load(open(os.path.join(DATA, "q11_results.json"), encoding="utf-8"))
    small = json.load(open(os.path.join(DATA, "small_primes_W7.json"), encoding="utf-8"))

    check("census has 664,578 odd primes", wfull["n_primes"] == 664578,
          "n=%d" % wfull["n_primes"])
    check("D7 nonzero set = {67,877}", sorted(map(int, wfull["D7_nonzero"])) == [67, 877],
          str(wfull["D7_nonzero"]))
    check("N7 nonzero set = {208121}", sorted(map(int, wfull["N7_nonzero"])) == [208121],
          str(wfull["N7_nonzero"]))
    check("F7 support empty", wfull["F7_nonzero"] == [])

    expected = {
        1000000: 3.006611680052643, 2000000: 3.0102403932427135,
        4000000: 3.003044488240942, 5000000: 2.9973409450727573,
        8000000: 3.002330040593179, 10000000: 3.0007334851049396,
        12000000: 3.000020038792876, 15000000: 2.9991245664894115,
        20000000: 3.000532080731319,
    }
    bad = []
    for row in wfull["table"]:
        K = int(row["K"])
        if abs(row["W"] - expected[K]) > 5e-6:
            bad.append((K, row["W"], expected[K]))
    check("Wbar table agrees with paper (9 rows)", not bad, str(bad[:2]))
    check("max Wbar <= 3.0103", max(r["W"] for r in wfull["table"]) <= 3.0103,
          "max=%.6f" % max(r["W"] for r in wfull["table"]))

    check("s=5 mean Z5", abs(q11["A1_moments_s5"]["mean"] - 0.501077) < 1e-6)
    check("s=5 var Z5", abs(q11["A1_moments_s5"]["var"] - 0.500387) < 1e-6)
    check("D5(1e7)=+716", abs(q11["A1_D_1e7"]["D5"] - 716.0) < 1e-9)
    check("F5 support = {37}", q11["F5_nonzero"] == [37])
    check("corr(Z5,Z7) = -0.00134",
          abs(q11["A2_corr_Z5_Z7"]["r"] + 0.00134) < 1e-8,
          str(q11["A2_corr_Z5_Z7"]))

    exp_small = {"3": 1, "5": 1, "7": 3, "11": 2, "67": 3, "877": 3, "208121": 5}
    check("small-prime W7 values", small == exp_small, str(small))

    # independent reflection checks: r=2 (all M) and midpoint r=3
    bad_ref = 0
    n_ref = 0
    bad_mid = 0
    for s in (3, 5, 7):
        for p in primes_upto(200):
            if p <= s + 2:
                continue
            p2 = p * p
            E = sum(pow(k, -s, p2) for k in range(1, p)) % p2
            for M in range(0, p):
                H = sum(pow(k, -s, p2) for k in range(1, p - M)) % p2
                R = (E + sum(pow(k, -s, p2) for k in range(1, M + 1))
                     + s * p * sum(pow(k, -(s + 1), p2) for k in range(1, M + 1))) % p2
                n_ref += 1
                if H != R:
                    bad_ref += 1
            # midpoint r=3
            if s in (3, 5, 7):
                p3 = p * p * p
                M = (p - 1) // 2
                E3 = sum(pow(k, -s, p3) for k in range(1, p)) % p3
                S8 = sum(pow(k, -(s + 1), p3) for k in range(1, M + 1)) % p3
                S9 = sum(pow(k, -(s + 2), p3) for k in range(1, M + 1)) % p3
                if (E3 + s * p * S8 + (s * (s + 1) // 2) * p * p * S9) % p3 != 0:
                    bad_mid += 1
    check("reflection r=2: %d checks, 0 failures" % n_ref, bad_ref == 0)
    check("midpoint r=3: 0 failures", bad_mid == 0)

    nfail = sum(1 for _, ok, _ in results if not ok)
    print("\n=== %d/%d checks PASS, %d FAIL ===" % (len(results) - nfail, len(results), nfail))
    return 0 if nfail == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
