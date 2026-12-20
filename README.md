# k-crypto-pkcs12

K0335 · 证书包读取 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

PKCS#12 PFX 证书包打开与完整性验证器，在交付受保护证书/私钥载荷前强制验证密码派生的 MAC 摘要与版本 v3，未验签绝不暴露载荷。

## 架构与安装

根门面 [`crypto_pkcs12.k`](crypto_pkcs12.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import crypto_pkcs12;`：

```sh
k add kense-labs/k-crypto-pkcs12 --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](crypto_pkcs12.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖 PFX 版本、口令匹配/错口令、单字节载荷篡改与 MAC 篡改共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
