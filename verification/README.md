# 有限域契约验证

- 实现提交 `6776b3936b38ccc82d099b16a25ec7f9cfd2d496`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为无拷贝借用租约管理器，在底层缓冲容量内分配互不重叠的半开区间租约，拒绝重叠、越界与空区间，支持释放后重借。
- [独立判据及枚举](model.k) 生成 43 个观察值，期望为真的有 3 个，为假的有 40 个。
- 输入边界为已有活动租约 [2,5) 下，枚举新借用区间起点 0..7 与终点 0..8（容量 8），核对重叠检测与活动计数不变式。
- 契约文件 SHA-256 为 `4cf0c1faa5ed6ed611a475a576756afe23a1ad9db186c21113cbde811dac48cf`。

## 结果

```text
states: 85 generated, 43 distinct, 0 left on queue, depth 2
actions (times enabled): Done=42 Evaluate=42
VERDICT: PASS
states: 87 generated, 44 distinct, 0 left on queue, depth 2
actions (times enabled): Done=43 Evaluate=43
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if io_zero_core::overlaps(start, end_pos, pool.starts[i], pool.ends[i])` 改为 `if start == pool.starts[i]` 后，第 2 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
