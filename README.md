# NATVPS_Init

Alpine Linux NAT VPS 的轻量交互式代理初始化脚本。部署官方 Xray-core + VLESS + REALITY + XTLS Vision，由 OpenRC 管理，不需要 Docker、管理面板、自有域名或证书。

## Requirements

- Alpine Linux（BusyBox ash / OpenRC），root SSH 权限。
- x86_64 或 aarch64；系统具备正常的 DNS、HTTPS 出站和准确时间。
- 服务商分配的公网 IPv4 地址（或指向该地址的域名）及 TCP NAT 映射。
- VPS 内部监听端口为 1024–65535，且未被占用。
- 本脚本仅支持全新安装；不会覆盖已有 Xray 配置、二进制、服务或账号。

## Usage

登录 VPS，以 root 执行：

```sh
apk add --no-cache curl ca-certificates
curl -fL https://raw.githubusercontent.com/Skyline-Gazer/NATVPS_Init/main/init.sh -o init.sh
sh init.sh
```

建议下载后先检查脚本（`less init.sh` 或 `cat init.sh`）；如需可复现部署，请将下载 URL 的 main 换成已审核的 commit SHA。不要使用 `curl | sh`，向导需要交互终端。

### Interactive setup

| 提示 | 应输入 | 默认值 |
| --- | --- | --- |
| Public IPv4 address or DNS hostname | 服务商提供的公网 IPv4 或域名，不是 VPS 内网 IP | 必填 |
| External TCP port assigned by provider | 服务商映射的公网 TCP 端口 | 必填 |
| Internal TCP listen port | NAT 转发目标端口 | 20876 |
| REALITY SNI hostname | 可从 VPS 访问且支持 TLS 1.3 / HTTP/2 的目标 | www.softbank.jp |
| Xray release tag | 官方 release tag，例如 v26.11.9 | latest stable |
| Confirm fresh installation | 确认后才安装 | N |

如果服务商规定公网和内网端口相同，就在两处输入相同的分配端口。默认内部端口只是示例，不代表所有 NAT VPS 都能映射该端口。

安装器检查目标 TLS 握手、证书、HTTP/2，下载官方发行 ZIP 并比对 SHA256，生成独立 UUID、X25519 密钥对、Short ID，测试配置，创建非 root 服务账号，启动 Xray 并检查监听，再设置开机自启。只提取 Xray 二进制，不安装 GeoIP/GeoSite 数据。

TLS 检查通过并不等于实际 REALITY 握手或公网映射通过，仍须用客户端验证。

### NAT mapping

在服务商面板配置 TCP 转发：

```text
Client -> PUBLIC_IP:EXTERNAL_PORT -> NAT gateway -> VPS_PRIVATE_IP:INTERNAL_PORT
```

例如外部端口 31001、内部端口 20876。客户端使用 31001。若有防火墙，只需放行实际使用的内部 TCP 端口；脚本不会修改防火墙、SSH、内核或服务商配置。无需开放 UDP 入站端口。

### Client import

```sh
sh init.sh link
# or:
cat /root/xray-client.txt
```

将生成的 VLESS URL 导入支持 REALITY / XTLS Vision 的客户端，例如 mihomo 兼容客户端。若客户端不支持 URI 导入，则按以下字段手动配置：

| Field | Value |
| --- | --- |
| type | vless |
| server | Public IPv4 / hostname |
| port | External TCP port |
| uuid | Generated UUID |
| network | tcp |
| tls | true |
| servername | Selected SNI |
| flow | xtls-rprx-vision |
| client-fingerprint | chrome |
| reality-opts.public-key | URI 中的 pbk |
| reality-opts.short-id | URI 中的 sid |
| udp | true (optional client capability) |

完整节点 URI 包含访问凭据，不要发到 GitHub、公开日志或截图中。服务端私钥仅保存在服务器配置文件中。

## Verification

```sh
sh init.sh status
rc-update show | grep xray
/usr/local/bin/xray run -test -config /etc/xray/config.json
```

从 Mac / DevBox 等 VPS 外部主机运行（替换示例地址与端口）：

```sh
nc -vz PUBLIC_IP EXTERNAL_PORT
```

TCP 可达后，使用支持 REALITY 的客户端导入节点并验证真实代理请求及出口 IP。最后可在维护窗口重启 VPS，再确认服务自启及节点可用。若 TCP 不通，优先检查服务商映射、内部监听端口和防火墙；若 TCP 通但代理失败，检查 UUID、pbk、sid、SNI、Flow、客户端版本、系统时间。

## Operations

| Command | Purpose |
| --- | --- |
| `sh init.sh --help` | Usage |
| `sh init.sh install` | Guided fresh installation |
| `sh init.sh status` | Version, service status and TCP listeners |
| `sh init.sh link` | Print private client URL (root only) |
| `rc-service xray start` | Start |
| `rc-service xray stop` | Stop |
| `rc-service xray restart` | Restart |
| `rc-service xray status` | Service status |
| `rc-update add xray default` | Enable boot startup |
| `rc-update del xray default` | Disable boot startup |

### Installed paths

- `/usr/local/bin/xray` — Xray executable
- `/etc/xray/config.json` — server configuration (root:xray, 0640)
- `/etc/init.d/xray` — OpenRC service, supervised automatic restart
- `/root/xray-client.txt` — private client URL (0600)

### Failure and maintenance

The installer refuses to overwrite existing Xray resources. On handled failure or interruption after confirmation it attempts to remove only the Xray resources it created; APK dependencies remain installed. SIGKILL, power loss or a failed rollback may leave partial files or a stale /run/natvps-init.lock. Inspect service state and paths before removing stale resources. Do not blindly delete an existing installation.

This is a fresh-install tool, not an updater/uninstaller. Back up configuration and credentials before manual upgrades. No automatic binary upgrades, IPv6 listener, BBR tuning, SSH hardening or system-wide package upgrades are included. The release checksum detects archive corruption/mismatch; it is not an independent release signature.

## References

- [Xray-core official releases](https://github.com/XTLS/Xray-core/releases)
- [Project X installation docs](https://xtls.github.io/en/document/install.html)
- [REALITY upstream](https://github.com/XTLS/REALITY)
- [Xray official installer (checksum format)](https://github.com/XTLS/Xray-install)

## Validation status

Initial implementation: remote repository publication; actual Alpine/OpenRC installation and end-to-end NAT/REALITY tests are required on the target VPS.
