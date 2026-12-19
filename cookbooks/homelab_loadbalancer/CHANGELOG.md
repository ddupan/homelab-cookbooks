# homelab_loadbalancer 变更记录

## [0.7.1](https://github.com/ddupan/homelab-cookbooks/compare/homelab_loadbalancer-v0.7.0...homelab_loadbalancer-v0.7.1) (2026-12-19)


### 依赖与维护

* **deps:** update cookbook third-party ([#38](https://github.com/ddupan/homelab-cookbooks/issues/38)) ([3a8780d](https://github.com/ddupan/homelab-cookbooks/commit/3a8780da3e48fcbd4e18e02838d640992a824d91))

## [0.7.0](https://github.com/ddupan/homelab-cookbooks/compare/homelab_loadbalancer-v0.6.2...homelab_loadbalancer-v0.7.0) (2026-12-19)


### 新功能

* **homelab_loadbalancer:** lb-agent 可加入 native 控制面 ([#32](https://github.com/ddupan/homelab-cookbooks/issues/32)) ([aa7e778](https://github.com/ddupan/homelab-cookbooks/commit/aa7e778a47235ce0f9ee13a86c1fc3f62208684a))


### 依赖与维护

* **deps:** update cookbook third-party ([#27](https://github.com/ddupan/homelab-cookbooks/issues/27)) ([f588605](https://github.com/ddupan/homelab-cookbooks/commit/f5886054ff6c91f4c5f25184264d55b59a6cb869))

## [0.6.2](https://github.com/ddupan/homelab-cookbooks/compare/homelab_loadbalancer-v0.6.1...homelab_loadbalancer-v0.6.2) (2026-12-03)


### 修复

* **homelab_loadbalancer:** 去掉 haproxy 单元的 RuntimeDirectory，升级后 agent 不再失去 socket ([1268c4b](https://github.com/ddupan/homelab-cookbooks/commit/1268c4b65d0217de075cc2c41c5e3cf22157ea07))
* **homelab_loadbalancer:** 去掉 haproxy 单元的 RuntimeDirectory，升级后 agent 不再失去 socket ([74df79d](https://github.com/ddupan/homelab-cookbooks/commit/74df79d6f05c8c6970b07ddeacb45bf4844cb641))

## [0.6.1](https://github.com/ddupan/homelab-cookbooks/compare/homelab_loadbalancer-v0.6.0...homelab_loadbalancer-v0.6.1) (2026-11-30)


### 修复

* **homelab_loadbalancer:** haproxy 暂降 3.4.8 ([1b4a476](https://github.com/ddupan/homelab-cookbooks/commit/1b4a47699ba3f361cd1fd7b9f839ec343a56e46e))


### 依赖与维护

* **deps:** update cookbook third-party ([47a58b9](https://github.com/ddupan/homelab-cookbooks/commit/47a58b953e837c8db143c18c5691173f4a9d74d9))
* **deps:** update cookbook third-party ([5cb3582](https://github.com/ddupan/homelab-cookbooks/commit/5cb3582d2d8dcf8cf1c568d862c721ac92f89632))

## [0.6.0](https://github.com/ddupan/homelab-cookbooks/compare/homelab_loadbalancer-v0.5.1...homelab_loadbalancer-v0.6.0) (2026-11-24)


### ⚠ BREAKING CHANGES

* **homelab_loadbalancer,homelab_compute,homelab_ayatori:** GitHub 上只有 v0.5.0 起的 release 附件，更早的 lb-agent 版本只在 Gitea。升级到这个 cookbook 版本时，policy 里的 agent version 要同时改到 0.5.0 或更新，或者显式传 url_base。

### 新功能

* **homelab_loadbalancer,homelab_compute,homelab_ayatori:** Ayatori 制品改从 GitHub 获取 ([8ae4e57](https://github.com/ddupan/homelab-cookbooks/commit/8ae4e57daca34424afb6843cb58bf85efcd8b781))


### 依赖与维护

* metadata 的 source_url 改为 GitHub ([1e7d691](https://github.com/ddupan/homelab-cookbooks/commit/1e7d691a30c2758915230c6df15fffc5c86d0e40))

## 0.5.1 (2026-11-18)

### 修复

- fix(homelab_loadbalancer): haproxy 固定到精确版本，补丁版本可被跟踪 (eb54af6)
