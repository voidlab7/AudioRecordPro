#!/bin/bash
# 主构建脚本 - 编译 AudioRecordApp（左右分栏版本）
set -euo pipefail

APP_NAME="Loocap"
PRODUCT_NAME="Loocap"
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_SRC_DIR="$ROOT_DIR/AudioRecordApp/Sources"
SDK_SRC_DIR="$ROOT_DIR/AudioRecordKit/Sources"
BUILD_DIR="$ROOT_DIR/build"
APP_DIR="$BUILD_DIR/$PRODUCT_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "🔨 [1/5] 清理旧构建..."
# macOS 26 App Management TCC 会拦截 rm 已签名 bundle（Operation not permitted）：
# 先 mv 挪走再删，rm 失败也不阻断构建（旧目录留在 build.trash-*，无副作用）
if [ -d "$BUILD_DIR" ]; then
  TRASH_DIR="${BUILD_DIR}.trash-$(date +%s)"
  mv "$BUILD_DIR" "$TRASH_DIR" 2>/dev/null || true
  rm -rf "$TRASH_DIR" 2>/dev/null || true
fi
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

echo "📦 [2/5] 收集源文件..."
# 收集 SDK 源文件
SDK_SOURCES=$(find "$SDK_SRC_DIR" -name "*.swift" 2>/dev/null | tr '\n' ' ')

# 收集 App 源文件
APP_SOURCES=$(find "$APP_SRC_DIR" -name "*.swift" 2>/dev/null | tr '\n' ' ')

echo "🔧 [3/5] 编译 Swift 源码..."
swiftc \
  -sdk "$(xcrun --show-sdk-path --sdk macosx)" \
  -target "$(uname -m)-apple-macosx13.0" \
  -file-prefix-map "$ROOT_DIR=." \
  -framework Cocoa \
  -framework AVFoundation \
  -framework CoreAudio \
  -framework AudioToolbox \
  -framework IOKit \
  -framework CryptoKit \
  -framework ServiceManagement \
  -framework ScreenCaptureKit \
  -framework Accelerate \
  -o "$MACOS_DIR/$APP_NAME" \
  $SDK_SOURCES \
  $APP_SOURCES

echo "✂️  [3.5/5] 剥离调试符号与本地符号（strip）..."
# 隐私与体积：发布二进制不携带 DWARF 调试信息/本地符号（strings 可见本机源码绝对路径）。
# 顺序铁律：必须发生在 codesign 之前——strip 改字节，签后再 strip 签名即失效。
if [ -f "$MACOS_DIR/$APP_NAME" ]; then
  ORIG_SIZE=$(stat -f %z "$MACOS_DIR/$APP_NAME")
  xcrun strip -S -x "$MACOS_DIR/$APP_NAME"
  NEW_SIZE=$(stat -f %z "$MACOS_DIR/$APP_NAME")
  echo "   ✅ 已 strip：${ORIG_SIZE} → ${NEW_SIZE} 字节（未来加 -g 时需配套 dsymutil 出 dSYM 再 strip）"
fi

echo "🧹 [3.6/5] 抹除二进制内嵌的本机绝对路径（同长替换）..."
# 背景：DispatchQueue.sync 等 SDK overlay 的默认参数（file: StaticString = #file）会在
# 调用点内嵌调用文件的绝对路径，-file-prefix-map 对这类字面量不生效（已实测）。
# 做法：strip 后、签名前，把 <工程根目录> 前缀做等长替换 → Mach-O 偏移不变、签名不受影响。
python3 - "$MACOS_DIR/$APP_NAME" "$ROOT_DIR" <<'PYEOF'
import sys
path, root = sys.argv[1], sys.argv[2]
prefix = root.encode()
data = bytearray(open(path, 'rb').read())
n = data.count(prefix)
if n:
    filler = b"/build" + b"." * (len(prefix) - 6)
    open(path, 'wb').write(bytes(data).replace(prefix, filler))
print(f"   已抹除 {n} 处内嵌路径")
PYEOF

echo "📋 [4/5] 复制资源..."
# 复制 Info.plist
if [ -f "$ROOT_DIR/AudioRecordApp/Resources/Info.plist" ]; then
  plutil -convert binary1 "$ROOT_DIR/AudioRecordApp/Resources/Info.plist" -o "$CONTENTS_DIR/Info.plist"
elif [ -f "$ROOT_DIR/Info.plist" ]; then
  plutil -convert binary1 "$ROOT_DIR/Info.plist" -o "$CONTENTS_DIR/Info.plist"
fi

# 复制资源文件
if [ -d "$ROOT_DIR/AudioRecordApp/Resources/Assets" ]; then
  rsync -a "$ROOT_DIR/AudioRecordApp/Resources/Assets/" "$RESOURCES_DIR/"
elif [ -d "$ROOT_DIR/assets" ]; then
  rsync -a "$ROOT_DIR/assets/" "$RESOURCES_DIR/"
fi

# i18n: 复制本地化资源（en.lproj / zh-Hans.lproj 的 Localizable.strings / InfoPlist.strings）
if [ -d "$ROOT_DIR/AudioRecordApp/Sources/L10n" ]; then
  find "$ROOT_DIR/AudioRecordApp/Sources/L10n" -name "*.lproj" -type d | while read -r lproj; do
    rsync -a "$lproj/" "$RESOURCES_DIR/$(basename "$lproj")/"
  done
  echo "   ✅ 本地化资源 (lproj) → App Resources"
fi

# REL-006: 外部转码器打包链路已移除——导出面收敛系统原生格式（WAV/M4A/FLAC/AIFF），
# bundle 不再携带任何三方可执行文件（App Store 对齐：Resources 内可执行文件是拒审项）

echo "🏷️  注入版本号..."
# 版本体系：CFBundleShortVersionString = <营销版本>.<build 号>（如 1.1.42，关于面板显示）；
# CFBundleVersion = 纯 build 号（Apple 语义：单调递增整数）；
# LoocapBuildCommit = 构建 commit，供追溯「这个 App 是哪次合并出的」。
# 营销版本单源：仓库根 VERSION；build 号单源：releases/BUILD_NUMBER（release-build.sh 递增）。
# 流水线（release-build.sh）通过 LOOCAP_VERSION / LOOCAP_BUILD / LOOCAP_BUILD_COMMIT 显式传入；
# 手动直接跑 build-app.sh 则用当前版本号重打包，不递增。
VERSION_FILE="$ROOT_DIR/VERSION"
LOOCAP_VERSION="${LOOCAP_VERSION:-$(cat "$VERSION_FILE" 2>/dev/null || echo "1.1")}"
LOOCAP_BUILD="${LOOCAP_BUILD:-$(cat "$ROOT_DIR/releases/BUILD_NUMBER" 2>/dev/null || echo 0)}"
FULL_VERSION="${LOOCAP_VERSION}.${LOOCAP_BUILD}"
BUILD_COMMIT="${LOOCAP_BUILD_COMMIT:-$(git -C "$ROOT_DIR" rev-parse --short HEAD 2>/dev/null || echo unknown)}"
PLIST="$CONTENTS_DIR/Info.plist"
if [ -f "$PLIST" ]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $FULL_VERSION" "$PLIST"
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $LOOCAP_BUILD" "$PLIST"
  /usr/libexec/PlistBuddy -c "Set :LoocapBuildCommit $BUILD_COMMIT" "$PLIST" 2>/dev/null \
    || /usr/libexec/PlistBuddy -c "Add :LoocapBuildCommit string $BUILD_COMMIT" "$PLIST"
  echo "   版本 ${FULL_VERSION}（build $LOOCAP_BUILD @ ${BUILD_COMMIT}）"
else
  echo "   ⚠️ 未找到 Info.plist，跳过版本注入"
fi

echo "🔐 [5/5] 代码签名..."
# INFRA-002: 优先用稳定身份 LoocapDev（自签证书，TCC 授权不随重编译重置）；
# 证书缺失时回退 adhoc（每次 cdhash 变化，TCC 当新 App，授权清零）
SIGN_IDENTITY="${LOOCAP_SIGN_IDENTITY:-LoocapDev}"
if security find-identity -v -p codesigning 2>/dev/null | grep -q "\"$SIGN_IDENTITY\""; then
  SIGN_FLAG=(--sign "$SIGN_IDENTITY")
  echo "   使用稳定签名身份: $SIGN_IDENTITY"
else
  SIGN_FLAG=(--sign -)
  echo "   ⚠️ 未找到 ${SIGN_IDENTITY}，回退 adhoc（重建后需重新授权录屏/麦克风）"
  echo "   修复: 见 docs/INFRA-002-证书重建路径.md"
fi
# 检查是否有 entitlements
ENTITLEMENTS=""
for candidate in \
  "$ROOT_DIR/AudioRecordApp/Resources/AudioRecordMac.entitlements" \
  "$ROOT_DIR/AudioRecordMac.entitlements" \
  "$ROOT_DIR/BuildResources/AudioRecordMac.entitlements"; do
  if [ -f "$candidate" ]; then ENTITLEMENTS="$candidate"; break; fi
done
if [ -n "$ENTITLEMENTS" ]; then
  codesign --force "${SIGN_FLAG[@]}" \
    --entitlements "$ENTITLEMENTS" \
    "$MACOS_DIR/$APP_NAME"
  codesign --force "${SIGN_FLAG[@]}" \
    --entitlements "$ENTITLEMENTS" \
    "$APP_DIR"
  echo "   ✅ 已签名（含 entitlements）"
else
  codesign --force "${SIGN_FLAG[@]}" "$MACOS_DIR/$APP_NAME"
  codesign --force "${SIGN_FLAG[@]}" "$APP_DIR"
  echo "   ✅ 已签名（无 entitlements）"
fi

echo "✅ 构建完成！"
echo "📂 应用位置: $APP_DIR"
echo "🚀 运行: open \"$APP_DIR\""
