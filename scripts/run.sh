#!/bin/bash

# 获取当前路径
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
cd "$SCRIPT_DIR"
cd ../

ENV_FILE=".env.dev"

# 读取配置项（格式：KEY='value'）
get_env() {
    grep -E "^$1=" "$ENV_FILE" | head -n 1 | cut -d'=' -f2- | tr -d "'\""
}

# 写入配置项（格式：KEY='value'）
set_env() {
    if grep -qE "^$1=" "$ENV_FILE"; then
        sed -i '' "s|^$1=.*|$1='$2'|" "$ENV_FILE"
    else
        echo "$1='$2'" >> "$ENV_FILE"
    fi
}

FLAVOR=$(get_env FLAVOR)
DEVICE_ID=$(get_env DEVICE_ID)

# 获取设备列表：id、平台、名称
if ! command -v python3 >/dev/null 2>&1; then
    echo "错误：需要 python3 来解析设备列表"
    exit 1
fi

DEVICE_LIST=$(flutter devices --machine | python3 -c '
import json, sys
raw = sys.stdin.read()
start = raw.find("[")
for d in (json.loads(raw[start:]) if start >= 0 else []):
    platform = d.get("targetPlatform", "")
    if d.get("id") and d.get("isSupported") and platform.startswith(("android", "ios")):
        print("%s\t%s\t%s" % (d["id"], platform, d.get("name", "")))
')

PLATFORM=""
if [ -z "$DEVICE_ID" ]; then
    if [ -z "$DEVICE_LIST" ]; then
        echo "错误：未找到可用设备，请连接设备或启动模拟器"
        exit 1
    fi

    # 列出设备供选择
    IDS=()
    PLATFORMS=()
    echo "请选择设备:"
    while IFS=$'\t' read -r id platform name; do
        IDS+=("$id")
        PLATFORMS+=("$platform")
        echo "  ${#IDS[@]}) $name ($id) [$platform]"
    done <<< "$DEVICE_LIST"

    while true; do
        if ! read -r -p "输入序号: " choice; then
            echo "未选择设备"
            exit 1
        fi
        if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#IDS[@]}" ]; then
            DEVICE_ID="${IDS[$((choice - 1))]}"
            PLATFORM="${PLATFORMS[$((choice - 1))]}"
            set_env DEVICE_ID "$DEVICE_ID"
            echo "已写入 DEVICE_ID=$DEVICE_ID 到 $ENV_FILE"
            break
        fi
        echo "无效序号，请重新输入"
    done
else
    PLATFORM=$(awk -F'\t' -v id="$DEVICE_ID" '$1 == id { print $2 }' <<< "$DEVICE_LIST")
fi

# iOS 不需要 flavor
if [[ "$PLATFORM" == ios* ]]; then
    echo "开始运行: 设备=$DEVICE_ID"
    flutter run -d "$DEVICE_ID"
    exit
fi

# FLAVOR 为空时，取 Android 第一个 flavor 并写入 env
if [ -z "$FLAVOR" ]; then
    FLAVOR=$(grep -oE 'create\("[^"]+"\)' android/app/build.gradle.kts | head -n 1 | sed -E 's/create\("([^"]+)"\)/\1/')
    if [ -z "$FLAVOR" ]; then
        echo "错误：未在 android/app/build.gradle.kts 中找到 flavor"
        exit 1
    fi
    set_env FLAVOR "$FLAVOR"
    echo "已写入 FLAVOR=$FLAVOR 到 $ENV_FILE"
fi

echo "开始运行: flavor=$FLAVOR, 设备=$DEVICE_ID"
flutter run --flavor "$FLAVOR" -d "$DEVICE_ID"
