#!/bin/bash

# 检查是否提供了参数
if [ -z "$1" ]; then
    echo "Usage: $0 <DOWNLOAD_DIR>"
    exit 1
fi

DOWNLOAD_DIR="$1"
RAW_DIR="${DOWNLOAD_DIR}/raw"
MMCIF_DIR="${DOWNLOAD_DIR}/mmcif"

# 确保目标文件夹存在
mkdir --parents "${MMCIF_DIR}"

echo "Counting remaining .cif files..."
# 统计RAW_DIR中剩下的 .cif 文件总数
TOTAL_FILES=$(find "${RAW_DIR}" -type f -name "*.cif" | wc -l)

if [ "$TOTAL_FILES" -eq 0 ]; then
    echo "No .cif files found to move. Proceeding to cleanup and indexing."
else
    echo "Found $TOTAL_FILES files. Starting to move..."
    
    COUNT=0
    # 遍历 RAW_DIR 下所有子目录中的 .cif 文件
    for file in "${RAW_DIR}"/*/*.cif; do
        # 确保文件存在（防止通配符匹配不到时的报错）
        if [ -f "$file" ]; then
            mv "$file" "${MMCIF_DIR}/"
            ((COUNT++))
            
            # 使用 \r 回车符在同一行更新进度
            printf "\rProgress: %d / %d files moved (%.2f%%)" \
                "$COUNT" "$TOTAL_FILES" "$(echo "scale=4; $COUNT/$TOTAL_FILES*100" | bc)"
        fi
    done
    echo "" # 打印换行符以结束进度条行
    echo "Move completed!"
fi

echo "Cleaning up empty directories in ${RAW_DIR}..."
find "${RAW_DIR}" -type d -empty -delete

echo "Generating new index mmcif.dat..."
cd "${DOWNLOAD_DIR}" || exit 1
ls mmcif > mmcif.dat

echo "All tasks finished successfully!"