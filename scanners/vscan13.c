// vscan13.c — FIXED version of vscan12 (previous scanner)
// Fixes:
//  (1) u64 overflow in H3 accumulation: for p>2^21, 2*p^3 > 2^64, so H3+i7q
//      can overflow u64.  Use unsigned __int128 and reduce mod p^3.
//  (2) generic s: vscan12 always used M^{-7} mod p^3 for H3 even when s!=7.
//      Here the s-th power is computed for the requested s.
// Valid range: p^3 < 2^64 (p <= 2,642,245) and no overflow now.
// Outputs: v13_s<S>_internal_d2.txt, v13_s<S>_endpoint_d2.txt, v13_s<S>_w7.csv
// Usage: gcc -O3 -fopenmp vscan13.c -o vscan13 && ./vscan13 <PMAX> <S> [threads]
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <omp.h>

typedef unsigned __int128 u128;
typedef uint64_t u64;

static inline u64 mulmod(u64 a, u64 b, u64 m){ return (u64)(((u128)a*b) % m); }
static u64 powmod(u64 a, u64 e, u64 m){ u64 r=1; while(e){ if(e&1) r=mulmod(r,a,m); a=mulmod(a,a,m); e>>=1; } return r; }

static uint8_t *sv; static int *pr; static int npr;
static void sieve(int n){
    sv=calloc(n+1,1);
    for(long long i=2;i<=n;i++) if(!sv[i]) if(i*i<=n) for(long long j=i*i;j<=n;j+=i) sv[j]=1;
    pr=malloc(sizeof(int)*400000); npr=0;
    for(int i=3;i<=n;i+=2) if(!sv[i]) pr[npr++]=i;
}

int main(int argc,char**argv){
    int PMAX = argc>1?atoi(argv[1]):2600000;
    int S    = argc>2?atoi(argv[2]):7;
    if(argc>3) omp_set_num_threads(atoi(argv[3]));
    if((long double)PMAX*PMAX*PMAX > 1.8446744e19L){ fprintf(stderr,"PMAX too large: p^3 overflows u64\n"); return 1; }
    sieve(PMAX);
    fprintf(stderr,"primes=%d s=%d threads=%d\n",npr,S,omp_get_max_threads());
    char f1[128],f2[128],f3[128];
    snprintf(f1,128,"v13_s%d_internal_d2.txt",S);
    snprintf(f2,128,"v13_s%d_endpoint_d2.txt",S);
    snprintf(f3,128,"v13_s%d_w7.csv",S);
    FILE *fin=fopen(f1,"w"), *fie=fopen(f2,"w"), *fw=fopen(f3,"w");
    fprintf(fw,"p,Wsum,Wcnt\n");
    long long ni2=0,ni3=0,ne2=0,ne3=0;
    clock_t t0=clock();
    #pragma omp parallel
    {
        u64 *A=NULL,*B=NULL; int cap=0;
        #pragma omp for schedule(dynamic) reduction(+:ni2,ni3,ne2,ne3)
        for(int idx=0; idx<npr; idx++){
            u64 p=(u64)pr[idx], p2=p*p, q=p2*p;
            if((int)p>cap){ cap=(int)p+8; A=realloc(A,sizeof(u64)*cap); B=realloc(B,sizeof(u64)*cap); }
            // inverses mod p
            A[0]=1; for(u64 j=1;j<p;j++) A[j]=mulmod(A[j-1],j,p);
            u64 cur=powmod(A[p-1],p-2,p);
            for(u64 j=p-1;j>=1;j--){ u64 iv=mulmod(cur,A[j-1],p); cur=mulmod(cur,j,p); A[j]=iv; }
            // inverses mod p^3
            B[0]=1; for(u64 j=1;j<p;j++) B[j]=mulmod(B[j-1],j,q);
            cur=powmod(B[p-1], p2*(p-1)-1, q);
            for(u64 j=p-1;j>=1;j--){ u64 iv=mulmod(cur,B[j-1],q); cur=mulmod(cur,j,q); B[j]=iv; }

            u64 H1=0;          // H mod p
            u128 H3=0;         // H mod p^3, no u64 overflow
            long long Wsum=0; int Wcnt=0;
            for(u64 M=1; M<p; M++){
                u64 x=A[M];
                u64 iSp;
                if(S==7){ u64 x2=mulmod(x,x,p), x4=mulmod(x2,x2,p); iSp=mulmod(mulmod(x4,x2,p),x,p); }
                else if(S==5){ u64 x2=mulmod(x,x,p), x4=mulmod(x2,x2,p); iSp=mulmod(x4,x,p); }
                else { iSp=1; for(int k=0;k<S;k++) iSp=mulmod(iSp,x,p); }
                H1 += iSp; if(H1>=p) H1-=p;
                u64 y=B[M];
                u64 iSq;
                if(S==7){ u64 y2=mulmod(y,y,q), y4=mulmod(y2,y2,q); iSq=mulmod(mulmod(y4,y2,q),y,q); }
                else if(S==5){ u64 y2=mulmod(y,y,q), y4=mulmod(y2,y2,q); iSq=mulmod(y4,y,q); }
                else { iSq=1; for(int k=0;k<S;k++) iSq=mulmod(iSq,y,q); }
                H3 = (H3 + (u128)iSq) % (u128)q;
                if(H1==0){
                    int d;
                    if(H3 % (u128)p2 == 0) d = (H3==0)?3:2; else d=1;
                    Wcnt++; Wsum += d;
                    if(d>=2){
                        if(M<=p-2){
                            ni2++; if(d==3) ni3++;
                            #pragma omp critical
                            { fprintf(fin,"%llu %llu %d\n",(unsigned long long)p,(unsigned long long)M,d); fflush(fin); }
                        } else {
                            ne2++; if(d==3) ne3++;
                            #pragma omp critical
                            { fprintf(fie,"%llu %d\n",(unsigned long long)p,d); fflush(fie); }
                        }
                    }
                }
            }
            #pragma omp critical
            fprintf(fw,"%llu,%lld,%d\n",(unsigned long long)p,Wsum,Wcnt);
        }
        free(A); free(B);
    }
    fclose(fin); fclose(fie); fclose(fw);
    fprintf(stderr,"DONE %.1fs internal_d2=%lld internal_d3=%lld endpoint_d2=%lld endpoint_d3=%lld\n",
            (double)(clock()-t0)/CLOCKS_PER_SEC, ni2,ni3,ne2,ne3);
    return 0;
}
