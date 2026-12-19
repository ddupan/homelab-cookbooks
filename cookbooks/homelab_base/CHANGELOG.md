# Changelog

## [0.6.1](https://github.com/ddupan/homelab-cookbooks/compare/homelab_base-v0.6.0...homelab_base-v0.6.1) (2026-12-19)


### 依赖与维护

* **deps:** update cookbook third-party ([#27](https://github.com/ddupan/homelab-cookbooks/issues/27)) ([f588605](https://github.com/ddupan/homelab-cookbooks/commit/f5886054ff6c91f4c5f25184264d55b59a6cb869))

## [0.6.0](https://github.com/ddupan/homelab-cookbooks/compare/homelab_base-v0.5.0...homelab_base-v0.6.0) (2026-11-30)


### 新功能

* **homelab_base:** 按 kernel.machine 选择 lego 与 spire-agent 的发布架构 ([7d4449a](https://github.com/ddupan/homelab-cookbooks/commit/7d4449aa2d2e546d1abe538c2cc4f85c4a239322))
* **homelab_base:** 按 kernel.machine 选择 lego 与 spire-agent 的发布架构 ([e99e42a](https://github.com/ddupan/homelab-cookbooks/commit/e99e42a9697edb024d5aeff5a275b69fd00c550f))

## [0.5.0](https://github.com/ddupan/homelab-cookbooks/compare/homelab_base-v0.4.6...homelab_base-v0.5.0) (2026-11-30)


### 新功能

* **homelab_base:** sshd 与 node_exporter 的监听地址可分别设置 ([a5b1e2c](https://github.com/ddupan/homelab-cookbooks/commit/a5b1e2c8cf995b84aca3dfcb25f8a8ac060de740))
* **homelab_base:** 信任 OpenBao SSH CA 的 issuer 列表 ([b763974](https://github.com/ddupan/homelab-cookbooks/commit/b763974b9be5d09e45bc59ed8893fe15dd19fa95))


### 修复

* **homelab_base:** ssh_ca_trust 支持 file:// 源，kitchen 模拟两个 issuer ([0419f1f](https://github.com/ddupan/homelab-cookbooks/commit/0419f1f731f78849c61e513ede60b45f12da239c))


### 依赖与维护

* **deps:** update cookbook third-party ([47a58b9](https://github.com/ddupan/homelab-cookbooks/commit/47a58b953e837c8db143c18c5691173f4a9d74d9))
* **deps:** update cookbook third-party ([5cb3582](https://github.com/ddupan/homelab-cookbooks/commit/5cb3582d2d8dcf8cf1c568d862c721ac92f89632))
* **deps:** update dependency go-acme/lego to v5.8.2 ([e520eef](https://github.com/ddupan/homelab-cookbooks/commit/e520eef3063bb98164a02652a11e3a11aae81029))

## [0.4.6](https://github.com/ddupan/homelab-cookbooks/compare/homelab_base-v0.4.5...homelab_base-v0.4.6) (2026-11-24)


### 依赖与维护

* metadata 的 source_url 改为 GitHub ([1e7d691](https://github.com/ddupan/homelab-cookbooks/commit/1e7d691a30c2758915230c6df15fffc5c86d0e40))
