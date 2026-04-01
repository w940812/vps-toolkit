#!/bin/bash
#
# VPS SSH Security & Configuration Script
# 一键配置 VPS SSH 安全设置
#
# Usage:
#   wget -O ssh_setup.sh https://raw.githubusercontent.com/w940812/ssh-security-setup/main/ssh_setup.sh && sudo bash ssh_setup.sh
#

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

LANG="zh"

echo ""
echo -e "${CYAN}========================================"
echo -e "     VPS SSH 安全配置脚本"
echo -e "========================================${NC}"
echo ""
echo -e "${YELLOW}请选择语言 / Select language:${NC}"
echo "1. 中文"
echo "2. English"
read -p "Select [1-2]: " LANG_CHOICE
if [[ "$LANG_CHOICE" == "2" ]]; then LANG="en"; fi

get_msg() {
    case $LANG in
        zh)
            case $1 in
                "title") echo "VPS SSH 安全配置脚本" ;;
                "desc") echo "修改 SSH 端口、禁用密码登录、配置密钥认证" ;;
                "need_root") echo "请使用 root 权限运行" ;;
                "current_port") echo "当前 SSH 端口" ;;
                "new_port") echo "输入新 SSH 端口 (22-65535)" ;;
                "port_in_use") echo "端口已被占用，请选择其他端口" ;;
                "port_invalid") echo "端口无效，请输入 22-65535 之间的数字" ;;
                "disable_password") echo "禁用密码登录?" ;;
                "yes_no") echo "是/否 [Y/n]" ;;
                "key_method") echo "公钥获取方式" ;;
                "key_paste") echo "直接粘贴公钥内容" ;;
                "key_file") echo "从文件读取公钥" ;;
                "key_generate") echo "生成新密钥对" ;;
                "enter_key") echo "请粘贴公钥内容 (以 ssh-rsa 开头):" ;;
                "invalid_key") echo "公钥格式无效，请重新输入" ;;
                "key_added") echo "公钥已添加" ;;
                "key_not_found") echo "公钥文件不存在" ;;
                "generate_key") echo "生成新的 SSH 密钥对..." ;;
                "key_saved") echo "私钥已保存到:" ;;
                "backup_sshd") echo "正在备份 SSH 配置文件..." ;;
                "config_updated") echo "SSH 配置已更新" ;;
                "restart_sshd") echo "是否现在重启 SSH 服务?" ;;
                "restarting_sshd") echo "正在重启 SSH 服务..." ;;
                "restart_later") echo "SSH 未重启，请稍后手动执行: systemctl restart sshd" ;;
                "restart_warning") echo "⚠️ 重启后请使用新端口和密钥登录!" ;;
                "login_test") echo "重要: 请在 新终端 中测试登录后再关闭当前会话!" ;;
                "complete") echo "配置完成!" ;;
                "port_changed") echo "SSH 端口已改为" ;;
                "password_disabled") echo "密码登录已禁用" ;;
                "password_enabled") echo "密码登录已启用" ;;
                "failed") echo "配置失败，请检查错误" ;;
            esac
            ;;
        en)
            case $1 in
                "title") echo "VPS SSH Security Setup Script" ;;
                "desc") echo "Modify SSH port, disable password login, configure key auth" ;;
                "need_root") echo "Please run as root" ;;
                "current_port") echo "Current SSH port" ;;
                "new_port") echo "Enter new SSH port (22-65535)" ;;
                "port_in_use") echo "Port is in use, please choose another" ;;
                "port_invalid") echo "Invalid port, please enter number between 22-65535" ;;
                "disable_password") echo "Disable password login?" ;;
                "yes_no") echo "Yes/No [Y/n]" ;;
                "key_method") echo "Public key method" ;;
                "key_paste") echo "Paste public key content directly" ;;
                "key_file") echo "Read from file" ;;
                "key_generate") echo "Generate new key pair" ;;
                "enter_key") echo "Paste public key content (starts with ssh-rsa):" ;;
                "invalid_key") echo "Invalid key format, please try again" ;;
                "key_added") echo "Public key added" ;;
                "key_not_found") echo "Public key file not found" ;;
                "generate_key") echo "Generating new SSH key pair..." ;;
                "key_saved") echo "Private key saved to:" ;;
                "backup_sshd") echo "Backing up SSH config..." ;;
                "config_updated") echo "SSH config updated" ;;
                "restart_sshd") echo "Restart SSH service now?" ;;
                "restarting_sshd") echo "Restarting SSH service..." ;;
                "restart_later") echo "SSH not restarted. Run manually: systemctl restart sshd" ;;
                "restart_warning") echo "⚠️ After restart, login with new port and key!" ;;
                "login_test") echo "Important: Test login in NEW terminal before closing this session!" ;;
                "complete") echo "Configuration complete!" ;;
                "port_changed") echo "SSH port changed to" ;;
                "password_disabled") echo "Password login disabled" ;;
                "password_enabled") echo "Password login enabled" ;;
                "failed") echo "Configuration failed, please check errors" ;;
            esac
            ;;
    esac
}

# Show header
echo ""
echo -e "${CYAN}========================================"
echo -e "     $(get_msg "title")"
echo -e "========================================${NC}"
echo ""
echo -e "${BLUE}$(get_msg "desc")${NC}"
echo ""

# Check root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}$(get_msg "need_root")${NC}"
   exit 1
fi

# Show current port
CURRENT_PORT=$(grep -E "^Port " /etc/ssh/sshd_config | awk '{print $2}' || echo "22")
echo -e "${BLUE}$(get_msg "current_port"):${NC} ${GREEN}${CURRENT_PORT}${NC}"
echo ""

# Get new port
read -p "$(get_msg 'new_port'): " NEW_PORT
while [[ -z "$NEW_PORT" ]] || ! [[ "$NEW_PORT" =~ ^[0-9]+$ ]] || [[ "$NEW_PORT" -lt 22 ]] || [[ "$NEW_PORT" -gt 65535 ]]; do
    if [[ -z "$NEW_PORT" ]] || ! [[ "$NEW_PORT" =~ ^[0-9]+$ ]]; then
        echo -e "${RED}$(get_msg "port_invalid")${NC}"
    elif [[ "$NEW_PORT" -lt 22 ]] || [[ "$NEW_PORT" -gt 65535 ]]; then
        echo -e "${RED}$(get_msg "port_invalid")${NC}"
    fi
    read -p "$(get_msg 'new_port'): " NEW_PORT
done

# Check if port is in use
if [[ "$NEW_PORT" != "$CURRENT_PORT" ]]; then
    if ss -tuln | grep -q ":$NEW_PORT "; then
        echo -e "${RED}$(get_msg "port_in_use")${NC}"
        exit 1
    fi
fi

echo ""
echo -e "${BLUE}$(get_msg "disable_password"):${NC}"
read -p "$(get_msg 'yes_no'): " DISABLE_PASSWORD
DISABLE_PASSWORD=${DISABLE_PASSWORD:-Y}

# Handle public key
ADD_KEY=0
PUBLIC_KEY=""
if [[ "$DISABLE_PASSWORD" =~ ^[Yy]$ ]]; then
    echo ""
    echo -e "${BLUE}$(get_msg "key_method"):${NC}"
    echo "1. $(get_msg "key_paste")"
    echo "2. $(get_msg "key_file")"
    echo "3. $(get_msg "key_generate")"
    read -p "Select [1-3]: " KEY_CHOICE
    KEY_CHOICE=${KEY_CHOICE:-1}
    
    case $KEY_CHOICE in
        1)
            # Paste public key directly
            echo ""
            echo -e "${YELLOW}$(get_msg "enter_key")${NC}"
            echo "(按 Ctrl+D 或 Ctrl+C 结束输入)"
            echo ""
            PUBLIC_KEY=$(cat)
            
            # Validate key format
            if [[ ! "$PUBLIC_KEY" =~ ^ssh-(rsa|ed25519|ecdsa) ]]; then
                echo -e "${RED}$(get_msg "invalid_key")${NC}"
                exit 1
            fi
            ADD_KEY=1
            ;;
        2)
            # Read from file
            read -p "$(get_msg 'key_path'): " KEY_FILE
            KEY_FILE=${KEY_FILE:-~/.ssh/id_rsa.pub}
            KEY_FILE="${KEY_FILE/#\~/$HOME}"
            KEY_FILE=$(eval echo "$KEY_FILE")
            
            if [[ ! -f "$KEY_FILE" ]]; then
                echo -e "${RED}$(get_msg "key_not_found")${NC}"
                exit 1
            fi
            
            PUBLIC_KEY=$(cat "$KEY_FILE")
            ADD_KEY=1
            ;;
        3)
            # Generate new key pair
            echo ""
            echo -e "${GREEN}$(get_msg "generate_key")${NC}"
            read -p "$(get_msg 'key_path'): " KEY_PATH
            KEY_PATH=${KEY_PATH:-$HOME/.ssh/id_rsa}
            KEY_PATH="${KEY_PATH/#\~/$HOME}"
            KEY_PATH=$(eval echo "$KEY_PATH")
            
            ssh-keygen -t ed25519 -f "$KEY_PATH" -N ""
            PUBLIC_KEY=$(cat "${KEY_PATH}.pub")
            ADD_KEY=1
            echo ""
            echo -e "${GREEN}$(get_msg "key_saved")${NC}"
            echo -e "${YELLOW}${KEY_PATH}${NC}"
            echo ""
            echo -e "${RED}⚠️ 请保存好私钥，禁用密码后只能通过私钥登录!${NC}"
            echo ""
            ;;
        *)
            echo -e "${RED}Invalid choice${NC}"
            exit 1
            ;;
    esac
fi

# Backup SSH config
echo ""
echo -e "${GREEN}$(get_msg "backup_sshd")${NC}"
BACKUP_FILE="/etc/ssh/sshd_config.backup.$(date +%Y%m%d%H%M%S)"
cp /etc/ssh/sshd_config "$BACKUP_FILE"
echo -e "${GREEN}Backup created: ${BACKUP_FILE}${NC}"

# Update SSH config
echo -e "${GREEN}$(get_msg "config_updated")${NC}"

# Create new sshd_config
cat > /etc/ssh/sshd_config << EOF
# SSH Server Configuration
# Backup file: $BACKUP_FILE

Port ${NEW_PORT}
Protocol 2
ListenAddress 0.0.0.0
ListenAddress ::

# Authentication
PermitRootLogin yes
PubkeyAuthentication yes
PasswordAuthentication no
PermitEmptyPasswords no
ChallengeResponseAuthentication no
UsePAM yes

# Security settings
X11Forwarding no
PrintMotd no
PrintLastLog yes
TCPKeepAlive yes
ClientAliveInterval 300
ClientAliveCountMax 3

# Max auth tries
MaxAuthTries 3
MaxSessions 2

# Disable unused authentication methods
KerberosAuthentication no
GSSAPIAuthentication no
HostbasedAuthentication no
IgnoreRhosts yes

# Logging
SyslogFacility AUTH
LogLevel INFO

# Subsystems
Subsystem sftp /usr/lib/openssh/sftp-server

# Allow specific users (optional, uncomment and modify)
# AllowUsers root ubuntu debian
EOF

# Add public key if specified
if [[ "$ADD_KEY" == 1 ]] && [[ -n "$PUBLIC_KEY" ]]; then
    mkdir -p ~/.ssh
    chmod 700 ~/.ssh
    echo "$PUBLIC_KEY" >> ~/.ssh/authorized_keys
    chmod 600 ~/.ssh/authorized_keys
    echo -e "${GREEN}$(get_msg "key_added")${NC}"
fi

# Ask before restarting SSH
echo ""
echo -e "${YELLOW}$(get_msg "restart_sshd")${NC}"
read -p "$(get_msg 'yes_no'): " RESTART_SSH
RESTART_SSH=${RESTART_SSH:-Y}

if [[ "$RESTART_SSH" =~ ^[Yy]$ ]]; then
    echo -e "${BLUE}$(get_msg "restarting_sshd")${NC}"
    systemctl restart sshd
    echo -e "${GREEN}SSH 已重启${NC}"
else
    echo -e "${YELLOW}SSH 未重启，请稍后手动执行: systemctl restart sshd${NC}"
fi

echo ""
echo -e "${CYAN}========================================"
echo -e "     $(get_msg "complete")"
echo -e "========================================${NC}"
echo ""
echo -e "${BLUE}$(get_msg "port_changed"):${NC} ${GREEN}${NEW_PORT}${NC}"
if [[ "$DISABLE_PASSWORD" =~ ^[Yy]$ ]]; then
    echo -e "${GREEN}$(get_msg "password_disabled")${NC}"
else
    echo -e "${YELLOW}$(get_msg "password_enabled")${NC}"
fi
if [[ "$ADD_KEY" == 1 ]]; then
    echo -e "${GREEN}$(get_msg "key_added")${NC}"
fi
echo ""
echo -e "${RED}$(get_msg "restart_warning")${NC}"
echo -e "${YELLOW}$(get_msg "login_test")${NC}"
echo ""
