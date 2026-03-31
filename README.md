# VPS Toolkit / VPS 工具箱

一个整合多种 VPS 常用功能的交互式脚本工具。

## 功能列表

| 功能 | 说明 |
|------|------|
| FRP 内网穿透 | FRP 客户端交互式配置，支持自定义端口 |
| SSH 安全配置 | 修改 SSH 端口、密钥认证、禁用密码登录 |

## 一键安装

```bash
wget -O vps_toolkit.sh https://raw.githubusercontent.com/w940812/vps-toolkit/main/vps_toolkit.sh && sudo bash vps_toolkit.sh
```

或使用 curl:

```bash
curl -O https://raw.githubusercontent.com/w940812/vps-toolkit/main/vps_toolkit.sh && sudo bash vps_toolkit.sh
```

## 使用方法

1. 下载脚本
2. 添加执行权限 `chmod +x vps_toolkit.sh`
3. 以 root 权限运行 `sudo ./vps_toolkit.sh`
4. 选择要使用的功能
5. 按照提示完成配置

## 界面预览

```
========================================
     VPS Toolkit / VPS 工具箱
========================================

请选择语言 / Select language:
1. 中文
2. English

========================================
     VPS 工具箱
========================================

简介: 一个脚本多种功能，方便管理 VPS

请选择功能:
1. FRP 内网穿透客户端
2. SSH 安全配置
0. 退出
```

## 功能详情

### FRP 内网穿透客户端

- 交互式配置
- 中英文支持
- 自动检测公网 IP
- 支持三种模式: SSH / SSH+HTTP / 自定义端口
- Systemd 服务自动启动

### SSH 安全配置

- 修改 SSH 连接端口
- 配置公钥认证
- 禁用密码登录
- 自动备份原配置

## 系统要求

- Linux 系统 (Ubuntu, Debian, CentOS 等)
- Root/sudo 权限
- curl 或 wget

## License

MIT
