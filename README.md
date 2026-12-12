# k-digest-murmur

K0311 · 非加密散列 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

实现 https://github.com/aappleby/smhasher/blob/master/src/MurmurHash3.cpp 对应的 x86 32 位和 x64 128 位算法，支持 32 位种子、分段更新和非破坏性快照，输出小端字节。拒绝未指定变体的名称。未覆盖 x86 128 位。本库仅用于非加密散列。

## 使用与验证

在消费项目运行 `k add kense-labs/k-digest-murmur` 和 `k lock`，然后在源码中使用 `import digest_murmur;`。

[实现](digest_murmur.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三种名称与三个种子、0–33 字节递增序列，使用 mmh3 5.2.0 固定向量比对整块和逐字节结果、尾块及失败保留。另测 abc、无效初始化后继续和快照重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
