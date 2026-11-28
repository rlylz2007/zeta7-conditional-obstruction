// vscan14.c — 一般奇数 s 的 Wolstenholme 型 deep 素数普查
//
// 判据（本轮定理 B 一般化，已对 s=3..15, p<=700 数值验证 0 失配）:
//   令 S_k = Σ_{j=1}^{(p-1)/2} j^{-k}.
//   定理 A: S_{s+1} ≡ 0 (mod p)          (s+1 偶, p-1 ∤ s+1)
//   记 σ = S_{s+1}/p (mod p).
//   deep(p,s) :<=> p^3 | H_{p-1}^{(s)} :<=> σ + ((s+1)/2)·S_{s+2} ≡ 0 (mod p)
//   闭式 D:      σ + ((s+1)/2)·S_{s+2} ≡ ((s+1)/(2(s+2)))·B_{p-s-2} (mod p)
//
// 只需 mod p^2 算术 => p 可至 4.29e9 (p^2 < 2^64). 复杂度 O(p·log s) 每素数.
// 用法: gcc -O3 -fopenmp vscan14.c -o vscan14
//       ./vscan14 <PMAX> <s1,s2,...> [gridstep]
//       gridstep>0 时在 [PMAX/2, PMAX] 每隔 gridstep 取素数抽样
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <omp.h>
typedef unsigned __int128 u128;
typedef uint64_t u64;
static inline u64 mulmod(u64 a,u64 b,u64 m){ return (u64)(((u128)a*b)%m); }
static u64 powmod(u64 a,u64 e,u64 m){ u64 r=1%m; while(e){ if(e&1)r=mulmod(r,a,m); a=mulmod(a,a,m); e>>=1;} return r; }

#define BLK (1u<<20)
static int MAXS = 0; static int *SLIST = NULL; static int NS = 0;

// 判定 deep(p,s)；同时可选返回 σ 与 S_{s+2}
static int deep_ps(u64 p, int s, u64 *sigma_out, u64 *Ssp2_out, u64 *pref){
  u64 p2 = p*p, half = (p-1)/2;
  u64 Ssp1 = 0;           // mod p^2
  u64 Ssp2 = 0;           // mod p
  for(u64 base=1; base<=half; base+=BLK){
    u64 hi = base+BLK-1; if(hi>half) hi=half;
    u64 n = hi-base+1;
    pref[0]=1;
    for(u64 i=0;i<n;i++) pref[i+1]=mulmod(pref[i], base+i, p2);
    u64 cur = powmod(pref[n], p*(p-1)-1, p2);        // phi(p^2)=p(p-1)
    for(u64 i=n;i>=1;i--){
      u64 j = base+i-1;
      u64 iv = mulmod(cur, pref[i-1], p2);            // j^{-1} mod p^2
      cur = mulmod(cur, j, p2);
      u64 a1 = powmod(iv, (u64)(s+1), p2);            // j^{-(s+1)} mod p^2
      Ssp1 += a1; if(Ssp1>=p2) Ssp1-=p2;
      u64 ivp = iv % p;
      u64 a2 = mulmod(a1 % p, ivp, p);                // j^{-(s+2)} mod p
      Ssp2 += a2; if(Ssp2>=p) Ssp2-=p;
    }
  }
  if(Ssp1 % p != 0){ if(sigma_out)*sigma_out=(u64)-1; return -1; }   // 定理 A 失配（不应发生）
  u64 sigma = Ssp1 / p;
  u64 T = (sigma + ((u64)(s+1)/2)*Ssp2) % p;
  if(sigma_out) *sigma_out = sigma;
  if(Ssp2_out)  *Ssp2_out  = Ssp2;
  return T == 0;
}

int main(int argc,char**argv){
  if(argc<3){ fprintf(stderr,"usage: vscan14 <PMAX> <s1,s2,...> [gridstep]\n"); return 1; }
  u64 PMAX = strtoull(argv[1],0,10);
  if((long double)PMAX*PMAX > 1.8446744e19L){ fprintf(stderr,"PMAX too large (cap 4.29e9)\n"); return 1; }
  long long gridstep = argc>3 ? atoll(argv[3]) : 0;
  // 解析 s 列表
  SLIST = malloc(sizeof(int)*64); NS=0;
  char *tok = strtok(argv[2], ",");
  while(tok && NS<64){ SLIST[NS++] = atoi(tok); tok = strtok(NULL, ","); }
  fprintf(stderr,"PMAX=%llu  s-list:", (unsigned long long)PMAX);
  for(int i=0;i<NS;i++) fprintf(stderr," %d", SLIST[i]);
  fprintf(stderr, gridstep? "  gridstep=%lld\n" : "  full\n", gridstep);

  // 素数表
  uint8_t *sv = calloc(PMAX+1,1);
  for(u64 i=3;i*i<=PMAX;i+=2) if(!sv[i]) for(u64 j=i*i;j<=PMAX;j+=2*i) sv[j]=1;
  u64 lo = gridstep ? PMAX/2 : 3;
  u64 *pl = malloc(sizeof(u64)*(PMAX/2+2)); u64 np=0;
  for(u64 i=(lo|1); i<=PMAX; i+=2) if(!sv[i]) pl[np++]=i;
  free(sv);
  fprintf(stderr,"primes to test: %llu\n",(unsigned long long)np);

  clock_t t0=clock();
  long long tested=0, thA_fail=0;
  int *hits = calloc(NS*4096, sizeof(int));   // 每 s 最多记 4096 个
  long long *nhit = calloc(NS, sizeof(long long));
  #pragma omp parallel
  {
    u64 *pref = malloc(sizeof(u64)*(BLK+2));
    #pragma omp for schedule(dynamic) reduction(+:tested,thA_fail)
    for(long long i=0;i<(long long)np;i++){
      u64 p = pl[i]; tested++;
      for(int k=0;k<NS;k++){
        int s = SLIST[k];
        if(p <= (u64)(s+2)) continue;
        u64 sg, S2;
        int r = deep_ps(p, s, &sg, &S2, pref);
        if(r < 0){
          #pragma omp atomic
          thA_fail++;
          continue;
        }
        if(r == 1){
          #pragma omp critical
          { printf("DEEP s=%d p=%llu sigma=%llu S%d=%llu\n", s,
                   (unsigned long long)p,(unsigned long long)sg,(s+2),(unsigned long long)S2);
            fflush(stdout);
            if(nhit[k] < 4096) hits[k*4096 + nhit[k]] = 0;  // 占位，实际清单见 stdout
            nhit[k]++; }
        }
      }
    }
    free(pref);
  }
  free(pl);
  fprintf(stderr,"DONE %.1fs tested=%lld 定理A失配=%lld\n",(double)(clock()-t0)/CLOCKS_PER_SEC,tested,thA_fail);
  for(int k=0;k<NS;k++)
    printf("SUMMARY s=%d tested=%lld deep_count=%lld\n", SLIST[k], tested, nhit[k]);
  return 0;
}
