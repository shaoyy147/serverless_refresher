#!/bin/bash

# 设置颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# 检查环境变量
if [ -z "$API_URL" ]; then
    echo -e "${RED}错误: API_URL 环境变量未设置${NC}"
    exit 1
fi

# 获取超时时间（默认2分钟）
TIMEOUT_MINUTES=${TIMEOUT_MINUTES:-2}
TIMEOUT_SECONDS=$((TIMEOUT_MINUTES * 60))

# 显示执行信息
echo -e "${PURPLE}==================== API请求开始 ====================${NC}"
echo -e "${BLUE}🔧 执行类型: ${EXECUTION_TYPE:-自动执行}${NC}"

if [ -n "$CUSTOM_MESSAGE" ] && [ "$CUSTOM_MESSAGE" != "手动触发执行" ]; then
    echo -e "${BLUE}📝 自定义消息: $CUSTOM_MESSAGE${NC}"
fi

# 记录开始时间
START_TIME=$(date '+%Y-%m-%d %H:%M:%S')
echo -e "${YELLOW}⏰ 开始时间: $START_TIME${NC}"
echo -e "${YELLOW}🌐 请求地址: [已隐藏保护]${NC}"
echo -e "${YELLOW}⏱️ 超时设置: $TIMEOUT_MINUTES 分钟 ($TIMEOUT_SECONDS 秒)${NC}"

# 执行API请求
echo -e "${BLUE}🚀 正在发送请求...${NC}"

HTTP_CODE=$(curl -s -o /tmp/response.txt -w "%{http_code}" \
    --max-time $TIMEOUT_SECONDS \
    --connect-timeout 30 \
    --retry 2 \
    --retry-delay 5 \
    "$API_URL")

# 检查curl命令的退出状态
CURL_EXIT_CODE=$?

# 记录结束时间
END_TIME=$(date '+%Y-%m-%d %H:%M:%S')
echo -e "${YELLOW}结束时间: $END_TIME${NC}"

# 判断请求结果
if [ $CURL_EXIT_CODE -eq 0 ]; then
    if [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then
        echo -e "${GREEN}✅ 请求成功${NC}"
        echo -e "${GREEN}HTTP状态码: $HTTP_CODE${NC}"
        
        # 显示响应内容的前200个字符（可选）
        if [ -f /tmp/response.txt ]; then
            RESPONSE_PREVIEW=$(head -c 200 /tmp/response.txt)
            echo -e "${GREEN}响应预览: $RESPONSE_PREVIEW${NC}"
        fi
    else
        echo -e "${RED}❌ 请求失败${NC}"
        echo -e "${RED}HTTP状态码: $HTTP_CODE${NC}"
        
        # 显示错误响应
        if [ -f /tmp/response.txt ]; then
            echo -e "${RED}错误响应:${NC}"
            cat /tmp/response.txt
        fi
        exit 1
    fi
else
    echo -e "${RED}❌ 请求失败${NC}"
    
    # 根据curl退出码显示具体错误
    case $CURL_EXIT_CODE in
        28)
            echo -e "${RED}错误: 请求超时（超过2分钟）${NC}"
            ;;
        6)
            echo -e "${RED}错误: 无法解析主机名${NC}"
            ;;
        7)
            echo -e "${RED}错误: 无法连接到服务器${NC}"
            ;;
        *)
            echo -e "${RED}错误: curl退出码 $CURL_EXIT_CODE${NC}"
            ;;
    esac
    exit 1
fi

# 清理临时文件
rm -f /tmp/response.txt

echo -e "${GREEN}✅ 任务完成${NC}"
echo -e "${PURPLE}==================== API请求结束 ====================${NC}"