# k-io-zero

K0020 · 无拷贝借用 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

无拷贝借用租约管理器，在底层缓冲容量内分配互不重叠的半开区间租约，拒绝重叠、越界与空区间，支持释放后重借。

## 架构与安装

根门面 [`io_zero.k`](io_zero.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import io_zero;`：

```sh
k add kense-labs/k-io-zero --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](io_zero.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：已有活动租约 [2,5) 下，枚举新借用区间起点 0..7 与终点 0..8（容量 8），核对重叠检测与活动计数不变式。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
