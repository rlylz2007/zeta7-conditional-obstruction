# 3 小时本机计算与收尾报告（2026-11-09 09:25–12:30）

**执行**：Lead + 7 个并行子智能体（vscan-auditor、w-l1-analyst、paper-proofreader、bernoulli-scout、external-math-auditor、external-overlap-analyst、external-numbers-verifier、cleanup-auditor、claim-verifier、data-archivist 中按时间启用）。
**授权**：用户离开约 3 小时，"让电脑跑到冒烟；检阅所有报告，把不严格/待审查/待收尾的工作拿出来，做本机验证和计算"。
**状态声明**：ζ(7) 仍未被证明；本报告全部新数字为 [数值]/[严格] 已标注；条件链仍依赖 (V)/(W) 等开放输入。

---

## 1. 本机重计算（已完成）

| 计算 | 规模/结果 | 时长 | 状态 | 产物 |
|---|---|---|---|---|
| vscan13 s=7 | p≤2.6×10⁶，189,879 素数；endpoint_d2=189,877，d3={7,67,877}；internal={(208121,35897,2)} | 3914.5 s（16 线程） | **DONE + 验证归档** | `work/v11scan/v13_s7_2.6e6/`；`notes/v13_scan_verification_2026-11-09.md` |
| vscan13 s=5 | p≤2.6×10⁶，189,879 素数；endpoint_d2=189,877，d3={5}；internal={(37,6,2),(93739,86322,2)} | 1872.8 s | **DONE**；与 v11 在 78,497 素数 0 失配、d3={5} 已复核 | `work/v11scan/run_v13_s5_2.6e6/` |
| Z7 census | p≤2.6×10⁶，189,879 素数，s=5/7 半区零点 + midpoint；O(P²) | 1035.9 s | **DONE** | `work/v11scan/run_z7_2.6e6/z7_census.csv` |
| **扩展 Wsplit** | 189,876 素数（p≥11）逐个验证 W=2+2Z+F+D+N：**0 失败、0 负 N**；加权 k̄_w(2.6e6)=0.499949，W̄=2.999900，Bound/K²=0.374765 | 数秒（组合） | **DONE** | `work/lead/wsplit_2600/`；`notes/wsplit_2600_2026-11-09.md` |
| t18r DEFICIT 高 K | K=6000..20000；Rlead/K² 单调 0.99679→0.99908；DEFICIT/K²≤5e-4 | 134 s | **DONE** | `work/T18/t18r_deficit_highK.json`；`notes/t18_highK_2026-11-09.md` |
| content 扩展 | K=46,48,50,52 完成（K=50 新值 A7=2.087349；K=52 新值 A7=2.153255）；K=54 完成（s=5 例外 p=59 gap 1）；K=56–60 运行中 | ~30 min | **部分完成** | `work/T13/t13r_content_final_46_48_50_52.json`；`t13r_content_final_54_56_58_60.json` |
| verify_all | **24/24 PASS**（新增 v13 s7/s5、high-K、扩展 Wsplit 检查） | 60–120 s | **PASS** | `paper/verify_all_result.json` |
| Lean 三文件 | 串行重跑 exit=0，axioms 仅 propext/Classical.choice/Quot.sound，无 sorry | ~460 s（高负载） | **PASS** | `work/lean/*.log` |
| ancillary 自检 | `verify_ancillary.py` 14/14 PASS（无需外部数据，含压缩数据） | 秒级 | **PASS** | `paper/ancillary_build/` |

## 2. 新科学/数值结果（本轮）

1. **(V) 数值范围实质扩展**：s=7 与 s=5 均到 p≤2.6×10⁶，事件集不变（max v=3：s7 {7,67,877}；s5 {5}），
   内部 d≥2 事件不变；与 v11 在重叠区 0 失配。这是 (V) 目前最强的数值证据（仍非证明）。
2. **W_s 精确分解扩展到 189,876 素数**：W=2+2Z+F+D+N 在 p≤2.6×10⁶ 全区间 0 失败、N≥0；
   加权零点均值 0.499949（K=2.6e6），距 (W) 阈值 0.95 约 1.9 倍余量；F,D,N 加权近 0。
3. **(A″)/Rlead 更强单调性**：K=120→20000 的 Rlead/K² 从 0.92066 单调升至 0.99908；
   DEFICIT/K²≤5×10⁻⁴（K≤20000），远低于 Lemma B′ 的 1/2 预算。
4. **content 新数据**：K=50 的 A7 新算 2.087349（旧表 2.087350）；K=52 新算；K=54,s=5 发现新例外 p=59（gap 1，p>K，属 content 修正侧）。
5. **v13 修复验证**：捕获 vscan12 的 u64 溢出（p>2^21 端点 d2 丢失 34,245 个）与 s=5 幂次 bug；
   vscan13 修复后通过 40 项自动核验（0 失败），并解释旧差异恰在溢出区。

## 3. 论文 v1.4（17 页）与 P0 修复

按 proofread + claim-verifier + cleanup backlog 修：
- H1 content-range 表述错误；H2 Vandiver/Kellner 书目；H3 Lemma p=2/绝对常数；H4 摘要加权口径；
- M1 交换恒等式补 midpoint 修正项 ΣF₇；M3 证书计数统一（24/24）；M4 引用 κ-coverage；
- P0-01 metadata 摘要改为与 main.tex 一致的纯文本；P0-04 (V) 程序 vscan11 + v13 扩展；P0-05 eq(25) 误差阈值改为 <3e-3/<5e-5（复算 2.74e-3/4.86e-5）；P0-06 Altuntaş 常数脚注；P0-07 补 Sanna/Wu–Chen/Fischler 引用与 Zenodo/hexagonmath 链接；P0-08 ancillary 自包含（14/14）；P0-09 β≤0.1844 来源句；P0-10 content 范围改为 K≤50（K>50 数据进程中）；
- 记号：A₁≡1、admissible kernel→nonnegative integrable、a_s/A_s 统一、p-adic B_s(j)→𝓑_s(j)；
- Table 1 K=50 行更新；Table 2 增 K=20000 列、K=5000 Bound7 填 0.3830；§6.2 高 K 句；§6.3 扩展 Wsplit 段；Appendix B 数据条目。
- 打包：`main.pdf` 17 页；`arxiv_source.zip`/`arxiv_submission.zip`/`arxiv_ancillary.zip` 已重建；
  `ARXIV_METADATA.md` 日期 9 Nov、Pages 17、摘要/关键词/步骤同步；`COVER_LETTER.md` 更新。

## 4. 报告审查结果

- `notes/cleanup_backlog_2026-11-09.md`：**P0=10、P1=12、P2=12；报告间矛盾 17、数据缺口 15、本机验证 14 条**。
  P0 中除 M5 全文记号统一（仅做最小项）外，其余已处理；剩余：Altuntaş 原文逐字核（需订阅）、10⁷ 逐素数数据（仅有 an independent external AI agent 聚合表）、Anand restricted（不可得）、M5 的 q/D/Δ₀ 全文统一（建议期刊版做）。
- `notes/paper_v13_claim_verification.md`：97 项自动检查，主体数值 PASS；修复后 content 范围、census 措辞、Lean 行数、Table 2 空缺、metadata/cover letter 均处理。
- `notes/data_manifest_2026-11-09.md/.json`：569 文件/65.8 MiB；46 组重复；外部 51、截断 7、作废 7；
  census 已复制进 `zeta7-r2/work/lead/census/` 并更新 verify_all；an independent external AI agent 数据（kp/r8/t19）已只读归档 `work/lead/external_ai_data/`。
- an independent external AI agent 第 13 轮报告审计：价值中、重合 60–80%；引理 4 为真新增，K3/K12/(E)/K5/K6 已降级；
  报告见 `notes/external-ai-audits` 等四份。

## 5. 当前剩余工作（诚实清单）

1. **content K=56–60** 在跑（K=56 s=7 较慢）；完成后可把论文 "K≤50" 升到 K≤60 并补表。
2. **(V) 全量形式**仍开放；数值只到 2.6×10⁶。
3. **(W) 仍开放**；本轮只是把 k̄_w 数据扩到 2.6×10⁶（统计证据，非证明）。
4. **M5 全文记号**（q 双义、D、Δ₀）建议期刊版统一；不影响 arXiv。
5. **Altuntaş 常数**：论文已加脚注"仅用 O(p^{2/3+ε})"；逐字核仍待订阅/原文。
6. **10⁷ census 逐素数数据**：只有 an independent external AI agent 聚合表；正文已注明联合计算与归档。
7. **arXiv 需要 math.NT endorsement**（唯一非本机可解项）。

## 6. 一句话总结

三小时内，机器完成了：两次 2.6×10⁶ 深度扫描、2.6×10⁶ 零点 census、189,876 素数的 Wsplit 精确分解、
K≤20000 的 DEFICIT/Rlead、content K≤54、Lean/证书全量复跑；同时把论文从 v1.1 修到 v1.4（17 页、24/24 证书、
自包含 ancillary），并把所有报告的 P0/P1/P2 缺口、数据清单和矛盾点整理成可执行收尾清单。
**ζ(7) 仍未证明；但本轮把"可复现的数值基础 + 条件定理的输入"推进到了目前最完整的状态。**

## 7. 追加核验（goal round 1）

- **新 Z7 census 与 an independent external AI agent kp_1e6 独立交叉**：78,497 个公共素数（p≤10⁶）上 k7half **0 失配**，Σk=39,706 逐位一致——新 census 在 ≤10⁶ 与外部数据完全吻合。
- **vscan13 s=5 核验**：189,879 行；与 v11 s=5 在 78,497 素数 Wsum **0 失配**；endpoint d3={5}；internal={37,93739}；已归档 `work/v11scan/v13_s5_2.6e6/` + SHA256。
- **最终证据**：`verify_all.py` 24/24 PASS；ancillary 自检 14/14 PASS；main.pdf 17 页、无 `??`；arxiv_source/ancillary zip 已重建。
