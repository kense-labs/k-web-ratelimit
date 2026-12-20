# k-web-ratelimit

K0450 · 访问配额 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

令牌桶访问配额限流器：单调时钟补充、突发容量封顶、按权重扣减与精确 retry_after_sec 计算。

## 架构与安装

根门面 [`web_ratelimit.k`](web_ratelimit.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import web_ratelimit;`：

```sh
k add kense-labs/k-web-ratelimit --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](web_ratelimit.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：容量、补充速率、时间推进、请求开销及桶空后的重试等待时间组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
