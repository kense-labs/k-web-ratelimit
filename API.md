# 访问配额接口草案

建议导入名为 `web_ratelimit`。以下为讨论用伪签名，未承诺 K ABI。

```text
allow_request(input, options) -> Result
ratelimit_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 请求上下文与应用规则，首个夹具使用「为访问配额构造最小有效请求上下文与应用规则，调用 allow_request。对照组覆盖匹配请求、未匹配请求和空正文」 |
| 成功 | 返回处理结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。错误路径也必须释放上下文 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
