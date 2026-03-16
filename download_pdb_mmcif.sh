#!/bin/bash

DOWNLOAD_DIR="$1"
RAW_DIR="${DOWNLOAD_DIR}/raw"
MMCIF_DIR="${DOWNLOAD_DIR}/mmcif" # 修改了文件夹名称

mkdir --parents "${RAW_DIR}"

# 1. 修改下载路径为 divided/mmCIF/
rsync --recursive --links --perms --times --compress --info=progress2 --delete --port=33444 \
  rsync.rcsb.org::ftp_data/structures/divided/mmCIF/ \
  "${RAW_DIR}"

echo "Unzipping all mmCIF files..."
find "${RAW_DIR}/" -type f -iname "*.gz" -exec gunzip {} +

echo "Flattening all mmCIF files..."
mkdir --parents "${MMCIF_DIR}"
find "${RAW_DIR}" -type d -empty -delete
for subdir in "${RAW_DIR}"/*; do
  # 2. 修改移动的文件后缀为 .cif
  mv "${subdir}/"*.cif "${MMCIF_DIR}"
done

find "${RAW_DIR}" -type d -empty -delete

cd "${DOWNLOAD_DIR}"
# 3. 生成新的索引
ls mmcif > mmcif.dat