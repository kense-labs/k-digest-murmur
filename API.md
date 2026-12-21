# 非加密散列接口草案

建议导入名为 `digest_murmur`。以下为讨论用伪签名，未承诺 K ABI。

```text
mix_bytes(alg, s, seed, out) -> i64
init(st, alg, seed) -> i64
update(st, s) -> i64
finish(st, out) -> i64
reset(st, seed) -> i64
digest_size(alg) -> i64
hash32(s, seed) -> u32
hash64(s, seed) -> u64
hex_digest(alg, s, seed, out) -> i64
murmur_diagnostic(error) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 字节序列与算法参数，首个夹具使用「为非加密散列构造最小有效字节序列与算法参数，调用 mix_bytes。对照组覆盖空输入、abc 和跨块边界输入」 |
| 成功 | 返回指纹或校验结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。未知算法不得自动降级 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
