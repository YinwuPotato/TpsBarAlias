# TpsBarAlias

[下载 1.0.3 版](https://github.com/YinwuPotato/TpsBarAlias/releases/latest)

**把 `/tpsbar` 变成 Canvas 内置命令 `/regionbar tps_bar` 的别名。**

Canvas（Folia 系服务端）自带一条按**区域（region）**统计的 TPS 条命令 `/regionbar tps_bar`，名字长、也不好记。
玩家输入 `/tpsbar` 即可使用原生 TPS 条，统计方式和权限检查由 Canvas 负责。

适用环境为 **Canvas 26.4.1**。`plugin.yml` 里已声明 `folia-supported: true`。

---

## 1.0.3 更新

- `/tpsbar` 只接受零个或一个参数。控制台未指定玩家或输入多余参数时会显示用法。
- 指定玩家后，在目标玩家所在区域执行转发。如果目标已离线、任务未能排入队列，或 Canvas 找不到 `/regionbar`，发送者会收到提示。
- 转发前会再次检查发送者是否在线，继续沿用原发送者的权限。

## 1. 为什么用"转发"而不是自己画 BossBar

Canvas 的 `RegionizedTpsBar` 是**按区域**统计的 —— 自己实现一套 BossBar 拿不到同样的数据，
还会和 Canvas 内置的TPS 条重复显示。所以本插件只是把命令**原样转发**过去：

```java
getServer().dispatchCommand(sender, "regionbar tps_bar");
```

**关键点：转发时保持"以发送者身份执行"**，所以 Canvas 的权限节点
`canvas.command.regionbar` 仍然会被正常检查 —— 没有该权限的玩家用 `/tpsbar` 一样会被拦下，
**不会提权**。本插件的 `tpsbar.use` 只是"能不能用这个别名"，不是"能不能看 TPS 条"。

---

## 2. Folia / Canvas 线程安全

Canvas 是区域化线程（Folia 系），玩家数据不能在别的区域的线程上碰。本插件的处理：

| 情况 | 行为 |
|---|---|
| `/tpsbar`（不带参数，玩家执行） | 玩家命令本身就跑在**该玩家的 region 线程**上 → 直接转发 |
| `/tpsbar <玩家>` | 在**目标玩家的 region 线程**上执行转发（`target.getScheduler().execute(...)`），避免跨区域访问 |

---

## 3. 命令与权限

| 命令 | 说明 | 权限 | 默认 |
|---|---|---|---|
| `/tpsbar` | 切换自己的区域 TPS 条（等价 `/regionbar tps_bar`） | `tpsbar.use` | 所有人 |
| `/tpsbar <玩家>` | 切换指定玩家的 TPS 条 | `tpsbar.use` 和 `tpsbar.others` | OP |

> 实际能否显示，仍取决于 Canvas 的 `canvas.command.regionbar` 权限。
> 控制台执行 `/tpsbar`（不带参数）只会收到用法提示。

---

## 4. 从源码构建

使用 JDK 25，在项目根目录打开 Windows 命令提示符。示例中 `%USERPROFILE%\Minecraft\Van` 是已启动过的 Canvas 服务端目录，需包含 `libraries` 和 `versions`。请将路径替换为自己的目录。

```bat
set "YINWU_SERVER_ROOT=%USERPROFILE%\Minecraft"
build.bat
```

构建脚本读取 Canvas API、服务端及 `libraries` 下的依赖，以 `--release 21` 编译并生成 `TpsBarAlias-1.0.3.jar`。请使用与目标服务端匹配的依赖版本。

## 5. 安装

1. 停服并移出旧版 JAR，把 `TpsBarAlias-1.0.3.jar` 放进 `plugins\`
2. 重启 Canvas（Bukkit 插件只在启动时加载）
3. 进游戏敲 `/tpsbar`，应出现与 `/regionbar tps_bar` 相同的 TPS 条

无需配置 —— 本插件**没有 `config.yml`**。

---

## 6. 文件清单

```
TpsBarAlias/
├─ build.bat                              # 一键构建（自动找 API jar 与服务端 jar）
├─ README.md
└─ src/
   ├─ plugin.yml                          # name/version/命令/权限/folia-supported
   └─ org/yinwu/tpsbar/TpsBarPlugin.java  # 全部逻辑
```

---

## 7. 已知边界

- **依赖 Canvas 内置命令存在**：`regionbar` 与 `tps_bar` 参数是 Canvas 提供的；换回普通 Paper/Folia
  会找不到 `/regionbar`，转发失败时插件会向发送者提示检查服务端命令。
- `api-version: '1.19'` 是为了兼容性写的宽值，实际依赖 Canvas 的区域命令和调度器。本版针对 26.4.1 构建。
- 不做 TPS 数据采集、不做显示样式定制 —— 那些都在 Canvas 里，改 `regionbar` 的配置生效。

---

## License | 许可证

LGPL-3.0 —— 见 [LICENSE](LICENSE)。
