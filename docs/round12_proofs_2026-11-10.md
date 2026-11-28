# 第 12 轮报告：哪些能证明、哪些不能（严格版，2026-11-10）

**对象**：an external AI assistant 第 12 轮报告（`work/r11/wolstenholme_general/`）。
**结论**：报告里的 **恒等式与判据能证明**（其中核心同余已由 Meštrović 2013 发表）；**双零点定理 F 能证明，但只是 D/E/σ 的短推论**；**估值阶梯 G 能证明（v≤3）**；**deep 素数的稀疏性/加权和 o(x) 不能证明**（开放，且报告中的“无条件可用”表述错误）；**(V)、(W)、ζ(7) 仍不能证明**。

## 0. 记号

p 为奇素数，s 为奇数 ≥3，p>s+2。令
\[
S_k=\sum_{j=1}^{(p-1)/2} j^{-k}\in\mathbb Z_p,\qquad
H=H_{p-1}^{(s)}=\sum_{j=1}^{p-1}j^{-s}.
\]
deep 定义为 \(p^3\mid H\)。

## 1. 能证明的部分

### 1.1 配对恒等式（可证）
\[
H\equiv -s\,p\,S_{s+1}-\frac{s(s+1)}2\,p^2S_{s+2}\pmod{p^3}. \tag{1}
\]
证明：对 \(1\le j\le (p-1)/2\)，因 \(s\) 奇，
\[
(p-j)^{-s}=(-1)^{-s}j^{-s}(1-p/j)^{-s}
=-j^{-s}\Bigl(1+s\frac pj+O(p^2)\Bigr),
\]
与 \(j^{-s}\) 配对求和即得 (1)。（模 \(p^3\) 只需保留到 \(p\) 项；模 \(p^4\) 时多出 \(S_{s+3}\) 项，见 §1.4。）

### 1.2 定理 D/E/σ（已发表，能证；报告为独立重证）
Meštrović（*Some Wolstenholme type congruences*, Math. Appl. (Brno) 2 (2013), 35–42, Zbl 1362.11027）对 \(l=1\)、s 奇给出
\[
H\equiv -\frac{s(s+1)}{2(s+2)}\,p^2\,B_{p-s-2}\pmod{p^3}. \tag{2}
\]
与 (1) 比较、除以 \(-s p^2\)，并记
\[
T:=\sigma+\frac{s+1}{2}S_{s+2},\qquad \sigma:=\frac{S_{s+1}}p\bmod p,
\]
得到报告中的定理 D：
\[
T\equiv \frac{s+1}{2(s+2)}B_{p-s-2}\pmod p. \tag{3}
\]
报告中的定理 E、推论 σ 也可由半区间 Faulhaber + Kummer 同余证明：
\[
S_{s+2}\equiv \frac{2-2^{s+2}}{s+2}B_{p-s-2},\qquad
\sigma\equiv \frac{(s+1)(2^{s+2}-1)}{2(s+2)}B_{p-s-2}\pmod p. \tag{4}
\]
**优先权**：(2) 已由 Meštrović 发表；报告的贡献是**独立初等重证 + 显式给出 S 系数**，不是该式的首次发现。我们的独立计算在 p<300、s=3..15 上 0 失配；报告的 840 组合核验也一致。

### 1.3 双零点定理 F（能证，且是一行推论）
**定理 F**：deep \(\iff \sigma\equiv0\) 且 \(S_{s+2}\equiv0\pmod p\)。

证明：
- 由 (1)，\(pS_{s+1}=p^2\sigma\pmod{p^3}\)，所以
  \[
  H\equiv -s p^2\Bigl(\sigma+\frac{s+1}{2}S_{s+2}\Bigr)=-s p^2T\pmod{p^3}.
  \]
  因 \(p\nmid s\)，deep \(\iff T\equiv0\pmod p\)。
- 由 (3)，\(T\equiv c_T B\pmod p\)，其中 \(B=B_{p-s-2}\)，\(c_T=(s+1)/(2(s+2))\not\equiv0\)（因 \(p>s+2\)）。故 deep \(\iff B\equiv0\)。
- 若 \(B\equiv0\)，由 (4) 得 \(\sigma\equiv0\) 且 \(S_{s+2}\equiv0\)。
- 反之若 \(\sigma\equiv0\) 且 \(S_{s+2}\equiv0\)，则 \(T\equiv0\)，故 deep。

∎

**注意**：这个证明不需要对系数 \(c_E,c_\sigma\) 是否为零分类；只需 \(c_T\ne0\)。报告 §2 的证明在退化系数处写得含糊，但结论是真的。另需强调：F 只是 (3)(4) 的推论，**不是“两个独立 p 进条件”**；\(\sigma,S_{s+2},T\) 都是同一个 \(B\) 的标量倍数，没有 1/p² 的独立稀疏性。报告 §4 已把启发式改回 1/p，这是正确的。

### 1.4 估值阶梯 G（v≤3 能证）
模 \(p^4\) 的配对展开为
\[
H\equiv -s pS_{s+1}-\frac{s(s+1)}2p^2S_{s+2}
-\frac{s(s+1)(s+2)}6p^3S_{s+3}\pmod{p^4}. \tag{5}
\]
因 \(s+3\) 为偶数，定理 A 的证明同样给出 \(S_{s+3}\equiv0\pmod p\)，故最后一项 \(\equiv0\pmod{p^4}\)。
取 \(S_{s+1}\) 的模 \(p^3\) 提升，写 \(S_{s+1}=p\sigma+p^2\tau\pmod{p^3}\)（\(\sigma\) 模 \(p^2\)），并取
\[
\widehat T:=s\sigma+\frac{s(s+1)}2S_{s+2}\pmod{p^2}.
\]
则
\[
H\equiv -p^2\bigl(\widehat T+s p\tau\bigr)\pmod{p^4}.
\]
若 \(v_p(\widehat T)\le1\)，则 \(s p\tau\) 的赋值更高，不改变前两项，得到
\[
v_p(H)=2+v_p(\widehat T). \tag{6}
\]
这正是报告的定理 G（v≤3 的范围）。若 \(v_p(\widehat T)\ge2\)，需要 \(p^4\) 层新项，不能由 (6) 判断。我们的独立精确计算在 p≤300、399 组合上 0 失配。

## 2. 不能证明的部分

### 2.1 deep 素数的稀疏性/加权和 o(x)
由 (2)/(3)，deep \(\iff p\mid \operatorname{num}(B_{p-s-2})\)，即 \(p\) 是一个 **index 为 \(p-s-2\) 的 irregular pair**。要证
\[
\sum_{p\le x,\,p^3\mid H_{p-1}^{(s)}} \log p=o(x)
\]
需要对**固定偏移的 irregular pair** 给出稀疏性；这是开放问题，且与 Wolstenholme 素数（s=1，已知仅 16843、2124679，无穷性未解）同级。报告中的“加权 ~log x·log log x”在算术上也写错了：若概率 ~1/p，则 \(\sum_{p\le x}\log p/p\sim\log x\)，不是 \(\log x\log\log x\)；而且这是启发式，不是“无条件可用”。

### 2.2 (V)、(W)、ζ(7)
- (V)：逐点 \(v_p(H_M^{(s)})\le6\)（所有 1≤M<p）仍是开放输入。deep 只是端点 M=p−1 的稀疏性，不能替代逐点界；第 11 轮的 (V-int)+(V-ep) 归约还漏了 2Z₇ 项，未修复。
- (W)：加权零点计数等分布，开放。
- ζ(7) 无理性：公开未解，本报告不改变。

## 3. 一句话回答

**能证明的是**：配对恒等式、Meštrović 同余的独立重证、deep⇔Bernoulli 判据、双零点 F（短推论）、估值阶梯 G（v≤3）。
**不能证明的是**：固定偏移 irregular pair 的稀疏性/加权 o(x)，以及 (V)、(W)、ζ(7)。
所以第 12 轮报告是一份**有价值的支线技术笔记**，不是主链突破；把它写成“双零点定理 + (V) 经典化归”会高估其地位。
