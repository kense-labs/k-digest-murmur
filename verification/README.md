# 有限域契约验证

- 实现提交 `aa46cd7553c2f409b44b8aa89fbb696e43cf90d3`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为实现 https://github.com/aappleby/smhasher/blob/master/src/MurmurHash3.cpp 对应的 x86 32 位和 x64 128 位算法，支持 32 位种子、分段更新和非破坏性快照，输出小端字节。拒绝未指定变体的名称。未覆盖 x86 128 位。本库仅用于非加密散列。
- [独立判据及枚举](model.k) 生成 306 个观察值，期望为真的有 204 个，为假的有 102 个。
- 输入边界为三种名称与三个种子、0–33 字节递增序列，使用 mmh3 5.2.0 固定向量比对整块和逐字节结果、尾块及失败保留。另测 abc、无效初始化后继续和快照重放。
- 契约文件 SHA-256 为 `f219e6f89a50a1134954bb2524621128ddbd5b89340caffc13671e795f810543`。

## 结果

```text
states: 611 generated, 306 distinct, 0 left on queue, depth 2
actions (times enabled): Done=305 Evaluate=305
VERDICT: PASS
states: 613 generated, 307 distinct, 0 left on queue, depth 2
actions (times enabled): Done=306 Evaluate=306
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `rotl(x, 13)` 改为 `rotl(x, 12)` 后，第 4 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
