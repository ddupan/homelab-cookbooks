# Changelog

## [0.8.0](https://github.com/ddupan/homelab-cookbooks/compare/homelab_ayatori-v0.7.1...homelab_ayatori-v0.8.0) (2026-12-19)


### 新功能

* **homelab_ayatori:** native 可让 LB 主机自行注册 ([#41](https://github.com/ddupan/homelab-cookbooks/issues/41)) ([e24843f](https://github.com/ddupan/homelab-cookbooks/commit/e24843f33e31fc7c6f32737a1d89ded3446fc9da))


### 修复

* **homelab_ayatori:** native 凭据首次签发时控制面单元尚不存在不再算失败 ([#40](https://github.com/ddupan/homelab-cookbooks/issues/40)) ([415b1a5](https://github.com/ddupan/homelab-cookbooks/commit/415b1a5b931d3b90bd77d25b13cf73a60a25866e))

## [0.7.1](https://github.com/ddupan/homelab-cookbooks/compare/homelab_ayatori-v0.7.0...homelab_ayatori-v0.7.1) (2026-12-19)


### 修复

* **homelab_ayatori:** native 在新节点上的 why-run 不再因用户不存在而失败 ([#37](https://github.com/ddupan/homelab-cookbooks/issues/37)) ([d5b473f](https://github.com/ddupan/homelab-cookbooks/commit/d5b473f0b07f3b6b2adedd9fffa3ea40105637e4))

## [0.7.0](https://github.com/ddupan/homelab-cookbooks/compare/homelab_ayatori-v0.6.1...homelab_ayatori-v0.7.0) (2026-12-19)


### 新功能

* **homelab_ayatori:** native 控制面 recipe（Dev PoC） ([#33](https://github.com/ddupan/homelab-cookbooks/issues/33)) ([3668981](https://github.com/ddupan/homelab-cookbooks/commit/3668981c9c6ea24ed9a6b4205e107709ea62eecc))


### 依赖与维护

* **deps:** update cookbook third-party ([#27](https://github.com/ddupan/homelab-cookbooks/issues/27)) ([f588605](https://github.com/ddupan/homelab-cookbooks/commit/f5886054ff6c91f4c5f25184264d55b59a6cb869))

## [0.6.1](https://github.com/ddupan/homelab-cookbooks/compare/homelab_ayatori-v0.6.0...homelab_ayatori-v0.6.1) (2026-11-30)


### 修复

* **homelab_ayatori:** k0s sha256 更新为 v1.37.2+k0s.0 官方值 ([20fce2c](https://github.com/ddupan/homelab-cookbooks/commit/20fce2cbcc9e0fa7c64eca17b8e74e8281bd1d01))


### 依赖与维护

* **deps:** update cookbook third-party ([47a58b9](https://github.com/ddupan/homelab-cookbooks/commit/47a58b953e837c8db143c18c5691173f4a9d74d9))
* **deps:** update cookbook third-party ([5cb3582](https://github.com/ddupan/homelab-cookbooks/commit/5cb3582d2d8dcf8cf1c568d862c721ac92f89632))

## [0.6.0](https://github.com/ddupan/homelab-cookbooks/compare/homelab_ayatori-v0.5.0...homelab_ayatori-v0.6.0) (2026-11-27)


### 新功能

* **homelab_ayatori:** gitops SA 可管理 RoleBinding ([80c0c95](https://github.com/ddupan/homelab-cookbooks/commit/80c0c9535845c27a8b1a9e652c46124984e4a56b))
* **homelab_ayatori:** gitops SA 可管理 RoleBinding ([194092c](https://github.com/ddupan/homelab-cookbooks/commit/194092cc395112298789cf66b492326d1e5ad00a))

## [0.5.0](https://github.com/ddupan/homelab-cookbooks/compare/homelab_ayatori-v0.4.0...homelab_ayatori-v0.5.0) (2026-11-25)


### 新功能

* **homelab_ayatori:** apiserver 接受 SPIFFE JWT-SVID ([c927cff](https://github.com/ddupan/homelab-cookbooks/commit/c927cffc51c2b51d6be89be1d412cd1d2840e299))
* **homelab_ayatori:** apiserver 接受 SPIFFE JWT-SVID ([38ef689](https://github.com/ddupan/homelab-cookbooks/commit/38ef689190e053adcabcbb54622c9f53516912df))
* **homelab_ayatori:** 部署 ayatori-api ([b589714](https://github.com/ddupan/homelab-cookbooks/commit/b589714c513bb906a9c91b6c40b86cb13957167f))
* **homelab_ayatori:** 部署 ayatori-api ([cffb40c](https://github.com/ddupan/homelab-cookbooks/commit/cffb40caf344ef20dc31d3256b432670e5e82d4d))


### 修复

* **homelab_ayatori:** ayatori-api 服务证书提前到 45 天重签 ([6052cd5](https://github.com/ddupan/homelab-cookbooks/commit/6052cd53f095d0b53c7087482e05864540986a80))
* **homelab_ayatori:** 首次开启 ayatori_api 时 why-run 不失败 ([17006e8](https://github.com/ddupan/homelab-cookbooks/commit/17006e81eaae75d3917e4d19925643f71e5d7d60))
* **homelab_ayatori:** 首次开启 ayatori_api 时 why-run 不失败 ([385893c](https://github.com/ddupan/homelab-cookbooks/commit/385893c6ba47ba44e3f5a4fc6774baa49439caff))

## [0.4.0](https://github.com/ddupan/homelab-cookbooks/compare/homelab_ayatori-v0.3.0...homelab_ayatori-v0.4.0) (2026-11-24)


### ⚠ BREAKING CHANGES

* **homelab_loadbalancer,homelab_compute,homelab_ayatori:** GitHub 上只有 v0.5.0 起的 release 附件，更早的 lb-agent 版本只在 Gitea。升级到这个 cookbook 版本时，policy 里的 agent version 要同时改到 0.5.0 或更新，或者显式传 url_base。

### 新功能

* **homelab_loadbalancer,homelab_compute,homelab_ayatori:** Ayatori 制品改从 GitHub 获取 ([8ae4e57](https://github.com/ddupan/homelab-cookbooks/commit/8ae4e57daca34424afb6843cb58bf85efcd8b781))


### 修复

* **homelab_ayatori:** systemd 正在自动重启的容器不再由 Chef 启动 ([c936250](https://github.com/ddupan/homelab-cookbooks/commit/c93625094655df85acec54c809c7f2a530d9990a))
* **homelab_ayatori:** 首次安装容器时不再在启动过程中 restart ([88927a3](https://github.com/ddupan/homelab-cookbooks/commit/88927a3d41bdbeb86531e5a8f92fe3c9ad9a7ef7))


### 依赖与维护

* metadata 的 source_url 改为 GitHub ([1e7d691](https://github.com/ddupan/homelab-cookbooks/commit/1e7d691a30c2758915230c6df15fffc5c86d0e40))
