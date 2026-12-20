# k-digest-murmur

K0311 · 非加密散列 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

实现 https://github.com/aappleby/smhasher/blob/master/src/MurmurHash3.cpp 对应的 x86 32 位和 x64 128 位算法，支持 32 位种子、分段更新和非破坏性快照，输出小端字节。拒绝未指定变体的名称。未覆盖 x86 128 位。本库仅用于非加密散列。

## 架构与安装

公开接口与实现位于 [`digest_murmur.k`](digest_murmur.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import digest_murmur;`：

```sh
k add kense-labs/k-digest-murmur --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](digest_murmur.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三种名称与三个种子、0–33 字节递增序列，使用 mmh3 5.2.0 固定向量比对整块和逐字节结果、尾块及失败保留。另测 abc、无效初始化后继续和快照重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
