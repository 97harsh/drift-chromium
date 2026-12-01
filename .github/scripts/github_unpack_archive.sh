#!/bin/bash -eux
set -o pipefail

# Unpacking script for GitHub Actions
# Drift: decompress with an explicit zstd pipe (so zstd's own errors show in the
# log), show free disk first, and retry once: a resumed run on Nov 16 died here
# with only "tar: Child process exited with status 1" although the archive was
# intact (verified separately).

echo "Checking sha256sum of archive:"
sha256sum -c sums.txt

_src_dir="$PWD/build/src"
ls -lrt
df -h /

mkdir -p build
_ok=0
for _attempt in 1 2; do
  echo "Extracting build archive (attempt $_attempt)"
  rm -rf build/src build/esbuild-node
  if zstd -dc build_src.tar.zst | tar -C build -xf -; then
    _ok=1
    break
  fi
  echo "::warning::Extracting the build archive failed (attempt $_attempt)"
  df -h /
done
if [[ "$_ok" != 1 ]]; then
  echo "::error::Could not extract the build archive"
  exit 1
fi

rm build_src.tar.zst

sudo df -h
sudo du -hs "$_src_dir"
