# 有限域契约验证

- 实现提交 `1dbd34be984efaafd461d934049e3774c0629723`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为PKCS#12 PFX 证书包打开与完整性验证器，在交付受保护证书/私钥载荷前强制验证密码派生的 MAC 摘要与版本 v3，未验签绝不暴露载荷。
- [独立判据及枚举](model.k) 生成 16 个观察值，期望为真的有 1 个，为假的有 15 个。
- 输入边界为覆盖 PFX 版本、口令匹配/错口令、单字节载荷篡改与 MAC 篡改共 32 组样本。
- 契约文件 SHA-256 为 `7d3d78d072beabb3601a99cc03dd9876bd9e5b33da008f725780e0e002aa09b8`。

## 结果

```text
states: 31 generated, 16 distinct, 0 left on queue, depth 2
actions (times enabled): Done=15 Evaluate=15
VERDICT: PASS
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if diff != 0 {` 改为 `if diff != 0 && false {` 后，第 4 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
