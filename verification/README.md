# 有限域契约验证

- 实现提交 `041e62807f5d7f3d4e1406c9d8372bf5d5630387`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为令牌桶访问配额限流器：单调时钟补充、突发容量封顶、按权重扣减与精确 retry_after_sec 计算。
- [独立判据及枚举](model.k) 生成 75 个观察值，期望为真的有 41 个，为假的有 34 个。
- 输入边界为容量、补充速率、时间推进、请求开销及桶空后的重试等待时间组合。
- 契约文件 SHA-256 为 `3d0c9a3c951a01f2e31289b6b208ddc55632a0caf6a96ea345ba3ff1d1efa017`。

## 结果

```text
states: 149 generated, 75 distinct, 0 left on queue, depth 2
actions (times enabled): Done=74 Evaluate=74
VERDICT: PASS
states: 151 generated, 76 distinct, 0 left on queue, depth 2
actions (times enabled): Done=75 Evaluate=75
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `bucket.tokens < cost` 改为 `bucket.tokens <= cost` 后，第 5 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
