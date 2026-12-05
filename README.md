# P2PC

Minecraft 联机模组：通过 P2P 隧道（sculk + iroh/QUIC）连接玩家，不依赖公网 IP 或内网穿透服务。房主创建房间并分享邀请码，好友输入邀请码后由客户端自动建立隧道并进入房间。

## 支持版本

| Minecraft | Fabric | Forge | NeoForge |
|---|---|---|---|
| 1.21     | ✅ | ✅ | ✅ |
| 1.21.1   | ✅ | ✅ | ✅ |
| 1.21.11  | ✅ | ✅ | ✅ |
| 26.3     | ✅ | ✅ | ✅ |

十二个组合共用同一份 `src/`，版本与加载器差异通过 Stonecutter 预处理注释（`//? if ... {`）分叉，依赖版本在 `versions/dependencies/*.properties`。

已知限制：Forge 1.21 没有 GUI 覆盖层注册入口，该版本不显示右上角连接图标，其余功能不变。

## 功能

- **房主**：暂停菜单的「对局域网开放」替换为 P2PC 房间设置页（游戏模式、允许作弊、端口、允许离线玩家、PvP、MOTD）。创建后进入房间页，显示邀请码、在线人数，可复制邀请码或停止房间。
- **加入**：校验邀请码后播放下界传送门过场；隧道建立成功自动连接本地端点进入世界，失败则显示错误页并可返回主界面。
- **状态**：右上角显示加载、高延迟、备用节点图标；原版社交界面追加 P2PC 连接列表行（直连/中继、RTT）。
- **平台**：jar 内含 Windows x86_64、Linux x86_64、Linux aarch64、macOS x86_64、macOS aarch64 五个平台的原生库，运行时按系统选择。
- **收尾**：离开世界或服务器时自动关闭隧道；配置持久化在 `config/p2pc-client.properties`。

## 架构

```
Java 模组层   a90pn.p2pc.client.*       界面、事件、配置
              a90pn.p2pc.Sculk.SculkClient   sculk 调用门面（Host/Join/状态/事件流）
              a90pn.p2pc.ffi.*         UniFFI 生成的 Panama FFM 绑定
原生层        sculk_ffi（Rust, cdylib）   UniFFI 导出层
              sculk core（Rust, iroh/QUIC）  隧道、打洞、中继、邀请码
```

原生库放在 jar 的 `natives/<platform>/`，运行时解包到临时目录并设置 `uniffi.component.sculk_ffi.libraryOverride` 后加载。

## 构建

要求 JDK 25。Java 目标按版本切换：1.21.x 为 `release 22`（FFM 需要），26.x 为 `release 25`（原版与加载器构件为 Java 25 字节码）。

```shell
# 当前激活版本（默认 1.21.1-fabric）
./gradlew buildActive

# 全部版本-加载器组合，产物收集到 build/libs
./gradlew buildAndCollect

# 切换/复位激活版本（提交前必须复位）
./gradlew "Set active project to 1.21.11-fabric"
./gradlew "Reset active project"
```

原生库在 `processResources` 阶段打包：`natives/<platform>/` 与本机 `sculk/sculk-main/target/release/` 的产物写入 jar 的 `natives/<platform>/`，使 jar 运行与 `runClient` 开发运行共用同一份资源。

修改 UDL 后重新生成绑定：

```shell
cd sculk/sculk-main
cargo build -p sculk-ffi --release
uniffi-bindgen-java generate ffi/src/sculk_ffi.udl -o ../../src/main/java -c ffi/bindgen-global.toml --metadata-no-deps
```

## 发布到 Modrinth / CurseForge

发布走 Stonecraft 内置的 [mod-publish-plugin](https://modmuss50.github.io/mod-publish-plugin/)（`build.gradle.kts` 里的 `publishMods` 块），一个 `publishMods` 会扇出到全部 12 个版本-加载器节点，每个节点各上传一个文件。

凭证从环境变量读（**不写进仓库**），Windows 下用脚本代劳：

```powershell
# 1. 把 publish.env.example 复制成 publish.env，填 5 个值
# 2. 先跑一遍干跑（只生成载荷到 build/publishMods，不上传）
.\scripts\publish.ps1 -DryRun
# 3. 确认无误后真发布
.\scripts\publish.ps1
```

| 环境变量 | 含义 |
|---|---|
| `MODRINTH_TOKEN` | Modrinth PAT（projects 读写 + versions 读写） |
| `MODRINTH_ID` | Modrinth 项目 ID（8 位） |
| `CURSEFORGE_TOKEN` | CurseForge 账号 API Token |
| `CURSEFORGE_SLUG` / `CURSEFORGE_ID` | CurseForge 项目 slug / 数字 ID |

`DO_PUBLISH=true` 才是真发布（脚本已处理）；`RELEASE_TYPE` 可强制 alpha / beta / release，不设时按 `mod.version` 自动判断。CI 里把这几个变量配成仓库 Secrets、在 release 流程里执行 `./gradlew publishMods` 即可。

## 多版本开发

- Stonecutter 的条件注释是预处理指令，既不能当死代码删除，也不能随意调整位置；`versions/*-*/` 是生成物，不提交。
- 改动共享 `src/` 后先执行 `Set active project to <version>-<loader>` 再做构建，否则非激活分支会参与编译。
- `build.gradle.kts` 会把 `maven.neoforged.net` 的仓库地址改写到 `neoforged.forgecdn.net`（该域名在部分网络环境下不可达）。

## 目录

| 路径 | 说明 |
|---|---|
| `src/main/java/a90pn/p2pc/` | 模组入口、sculk 门面、生成绑定 |
| `src/main/java/a90pn/p2pc/client/` | 客户端界面、HUD、事件注册、配置 |
| `src/main/java/a90pn/p2pc/compat/` | 跨版本绘制/控件/输入兼容层 |
| `src/main/java/a90pn/p2pc/mixin/` | Mixin 注入点 |
| `sculk/` | Rust 工作区（core / cli / ffi） |
| `natives/` | 各平台原生库（构建时打进 jar） |
| `tools/anim/` | 过场动画 sprite sheet 生成与校验脚本 |

## 开发者

1. A90PN
2. ZhgnNo（界面素材）

## 致谢

- [sculk](https://github.com/KercyDing/sculk)：Rust 侧 P2P 隧道核心
- [iroh](https://github.com/n0-computer/iroh)：QUIC、打洞与中继
- [UniFFI](https://mozilla.github.io/uniffi-rs/)、[uniffi-bindgen-java](https://github.com/IronCoreLabs/uniffi-bindgen-java)：Rust ↔ Java 绑定
