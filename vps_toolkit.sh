#!/bin/bash
#
# VPS Toolkit - One Script for Multiple Functions
# VPS 工具箱 - 一个脚本多种功能
#
# Usage:
#   wget -O vps_toolkit.sh https://raw.githubusercontent.com/w940812/vps-toolkit/main/vps_toolkit.sh && sudo bash vps_toolkit.sh
#

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

LANG="zh"

# Language selection
echo ""
echo -e "${CYAN}========================================"
echo -e "     VPS Toolkit / VPS 工具箱"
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
                "title") echo "VPS 工具箱" ;;
                "menu") echo "请选择功能" ;;
                "frp") echo "FRP 内网穿透客户端" ;;
                "ssh") echo "SSH 安全配置" ;;
                "exit") echo "退出" ;;
                "need_root") echo "请使用 root 权限运行" ;;
                "invalid") echo "无效选择，请重新选择" ;;
                "not_impl") echo "该功能暂未实现" ;;
                "thanks") echo "谢谢使用!" ;;
            esac
            ;;
        en)
            case $1 in
                "title") echo "VPS Toolkit" ;;
                "menu") echo "Please select a function" ;;
                "frp") echo "FRP Intranet Penetration Client" ;;
                "ssh") echo "SSH Security Configuration" ;;
                "exit") echo "Exit" ;;
                "need_root") echo "Please run as root" ;;
                "invalid") echo "Invalid choice, please try again" ;;
                "not_impl") echo "Function not implemented yet" ;;
                "thanks") echo "Thanks for using!" ;;
            esac
            ;;
    esac
}

show_banner() {
    if [[ "$LANG" == "zh" ]]; then
        echo ""
        echo -e "${CYAN}========================================"
        echo -e "     $(get_msg "title")"
        echo -e "========================================${NC}"
        echo ""
        echo -e "${BLUE}简介:${NC} 一个脚本多种功能，方便管理 VPS"
        echo ""
        echo -e "${YELLOW}$(get_msg "menu"):${NC}"
        echo "1. $(get_msg "frp")"
        echo "2. $(get_msg "ssh")"
        echo "0. $(get_msg "exit")"
        echo ""
    else
        echo ""
        echo -e "${CYAN}========================================"
        echo -e "     $(get_msg "title")"
        echo -e "========================================${NC}"
        echo ""
        echo -e "${BLUE}Description:${NC} One script, multiple functions for VPS management"
        echo ""
        echo -e "${YELLOW}$(get_msg "menu"):${NC}"
        echo "1. $(get_msg "frp")"
        echo "2. $(get_msg "ssh")"
        echo "0. $(get_msg "exit")"
        echo ""
    fi
}

# Check root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}$(get_msg "need_root")${NC}"
   exit 1
fi

while true; do
    show_banner
    read -p "Select [0-2]: " CHOICE
    
    case $CHOICE in
        1)
            echo ""
            echo -e "${GREEN}========================================"
            echo -e "     $(get_msg "frp")"
            echo -e "========================================${NC}"
            echo ""
            
            # Download and run FRP script
            FRP_SCRIPT="/tmp/frp_setup_$(date +%s).sh"
            echo -e "${BLUE}正在下载 FRP 安装脚本...${NC}"
            
            if command -v curl &> /dev/null; then
                curl -L -o "$FRP_SCRIPT" "https://raw.githubusercontent.com/w940812/frp-interactive-setup/main/frp_setup.sh" 2>/dev/null
            elif command -v wget &> /dev/null; then
                wget -O "$FRP_SCRIPT" "https://raw.githubusercontent.com/w940812/frp-interactive-setup/main/frp_setup.sh" 2>/dev/null
            else
                echo -e "${RED}需要 curl 或 wget${NC}"
                exit 1
            fi
            
            if [[ -f "$FRP_SCRIPT" ]] && [[ -s "$FRP_SCRIPT" ]]; then
                chmod +x "$FRP_SCRIPT"
                bash "$FRP_SCRIPT"
                rm -f "$FRP_SCRIPT"
            else
                echo -e "${RED}下载失败，请检查网络连接${NC}"
            fi
            break
            ;;
        2)
            echo ""
            echo -e "${GREEN}========================================"
            echo -e "     $(get_msg "ssh")"
            echo -e "========================================${NC}"
            echo ""
            
            # Download and run SSH script
            SSH_SCRIPT="/tmp/ssh_setup_$(date +%s).sh"
            echo -e "${BLUE}正在下载 SSH 安全配置脚本...${NC}"
            
            if command -v curl &> /dev/null; then
                curl -L -o "$SSH_SCRIPT" "https://raw.githubusercontent.com/w940812/ssh-security-setup/main/ssh_setup.sh" 2>/dev/null
            elif command -v wget &> /dev/null; then
                wget -O "$SSH_SCRIPT" "https://raw.githubusercontent.com/w940812/ssh-security-setup/main/ssh_setup.sh" 2>/dev/null
            else
                echo -e "${RED}需要 curl 或 wget${NC}"
                exit 1
            fi
            
            if [[ -f "$SSH_SCRIPT" ]] && [[ -s "$SSH_SCRIPT" ]]; then
                chmod +x "$SSH_SCRIPT"
                bash "$SSH_SCRIPT"
                rm -f "$SSH_SCRIPT"
            else
                echo -e "${RED}下载失败，请检查网络连接${NC}"
            fi
            break
            ;;
        0)
            echo ""
            echo -e "${GREEN}$(get_msg "thanks")${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}$(get_msg "invalid")${NC}"
            ;;
    esac
done
