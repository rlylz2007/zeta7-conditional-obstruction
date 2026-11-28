# Scanners

C sources for the p-adic valuation scans used in the paper.

| File | Purpose |
|---|---|
| `vscan13.c` | fixed s=5/7 scanner for W_s = Σ min(v_p(H_M^(s)), 3), modulus p³; valid up to p ≤ 2.6×10⁶ (u128 arithmetic) |
| `vscan_z7.c` | half-interval zero census for s=5/7 (mod p), O(P²) |
| `vscan14.c` | general odd-s deep-prime scanner using the mod p² criterion (Meštrović/Glaisher); **not** a proof of (V) |

## Build

```bash
gcc -O3 -fopenmp vscan13.c -o vscan13
gcc -O3 -fopenmp vscan_z7.c -o vscan_z7
gcc -O3 -fopenmp vscan14.c -o vscan14
```

## Usage (examples)

```bash
./vscan13 2600000 7 16 > v13_s7.log
./vscan_z7 2600000 16 > z7.log
./vscan14 1000000 3,5,7,9,11,13,15 > deep_census.txt
```

These programs produce **numerical data**, not proofs. The paper's (V)/(W)
inputs remain open; the endpoint criterion is classical (Glaisher; Meštrović
2013; Gy 2019).
