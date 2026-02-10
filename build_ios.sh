#!/bin/bash
# DeSmuME iOS LibRetro 构建脚本

set -e  # 出错时退出

echo "================================================"
echo "  DeSmuME iOS LibRetro Core Build Script"
echo "================================================"

# 设置变量
CORE_DIR="desmume/src"
BUILD_DIR="build/ios-arm64"
FRAMEWORK_NAME="desmume.libretro.framework"
TARGET_NAME="desmume.libretro"

# 清理旧构建
echo "清理旧构建目录..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# 设置编译器和标志
export CC="clang"
export CXX="clang++"
export IOSSDK=$(xcrun --sdk iphoneos --show-sdk-path)

# iOS 编译标志
ARCH_FLAGS="-arch arm64"
MIN_IOS_VERSION="-miphoneos-version-min=14.0"
SYSROOT_FLAGS="-isysroot $IOSSDK"

# 基础编译标志
BASE_CFLAGS="$ARCH_FLAGS $MIN_IOS_VERSION $SYSROOT_FLAGS -fembed-bitcode -DIOS -D__IOS__ -DAPPLE_ATOMICS"
BASE_CXXFLAGS="$BASE_CFLAGS -std=gnu++11 -DUSE_POSIX_MEMALIGN -D__RETRO_ARM__"

# 优化标志
OPT_FLAGS="-O3 -DNDEBUG -ffast-math"

# 组合标志
CFLAGS="$BASE_CFLAGS $OPT_FLAGS -fPIC"
CXXFLAGS="$BASE_CXXFLAGS $OPT_FLAGS -fPIC -fpermissive"

# libretro 相关标志
CFLAGS="$CFLAGS -D__LIBRETRO__"
CXXFLAGS="$CXXFLAGS -D__LIBRETRO__"

# 包含目录
INCDIR="-I$CORE_DIR -I$CORE_DIR/libretro -I$CORE_DIR/libretro-common/include"

# 定义源文件
echo "收集源文件..."

# C++ 源文件
SOURCES_CXX=(
    "$CORE_DIR/armcpu.cpp"
    "$CORE_DIR/arm_instructions.cpp"
    "$CORE_DIR/bios.cpp"
    "$CORE_DIR/cp15.cpp"
    "$CORE_DIR/movie.cpp"
    "$CORE_DIR/Database.cpp"
    "$CORE_DIR/ROMReader.cpp"
    "$CORE_DIR/metaspu/metaspu.cpp"
    "$CORE_DIR/debug.cpp"
    "$CORE_DIR/emufile.cpp"
    "$CORE_DIR/encrypt.cpp"
    "$CORE_DIR/FIFO.cpp"
    "$CORE_DIR/firmware.cpp"
    "$CORE_DIR/GPU.cpp"
    "$CORE_DIR/mc.cpp"
    "$CORE_DIR/path.cpp"
    "$CORE_DIR/readwrite.cpp"
    "$CORE_DIR/wifi.cpp"
    "$CORE_DIR/MMU.cpp"
    "$CORE_DIR/NDSSystem.cpp"
    "$CORE_DIR/render3D.cpp"
    "$CORE_DIR/rtc.cpp"
    "$CORE_DIR/saves.cpp"
    "$CORE_DIR/slot1.cpp"
    "$CORE_DIR/slot2.cpp"
    "$CORE_DIR/SPU.cpp"
    "$CORE_DIR/matrix.cpp"
    "$CORE_DIR/gfx3d.cpp"
    "$CORE_DIR/thumb_instructions.cpp"
    "$CORE_DIR/utils/colorspacehandler/colorspacehandler.cpp"
    "$CORE_DIR/utils/guid.cpp"
    "$CORE_DIR/utils/advanscene.cpp"
    "$CORE_DIR/utils/datetime.cpp"
    "$CORE_DIR/utils/emufat.cpp"
    "$CORE_DIR/utils/xstring.cpp"
    "$CORE_DIR/utils/decrypt/crc.cpp"
    "$CORE_DIR/utils/decrypt/decrypt.cpp"
    "$CORE_DIR/utils/decrypt/header.cpp"
    "$CORE_DIR/utils/vfat.cpp"
    "$CORE_DIR/utils/tinyxml/tinystr.cpp"
    "$CORE_DIR/utils/tinyxml/tinyxml.cpp"
    "$CORE_DIR/utils/tinyxml/tinyxmlerror.cpp"
    "$CORE_DIR/utils/tinyxml/tinyxmlparser.cpp"
    "$CORE_DIR/filter/deposterize.cpp"
    "$CORE_DIR/filter/xbrz.cpp"
    "$CORE_DIR/addons/slot2_auto.cpp"
    "$CORE_DIR/addons/slot2_mpcf.cpp"
    "$CORE_DIR/addons/slot2_paddle.cpp"
    "$CORE_DIR/addons/slot2_gbagame.cpp"
    "$CORE_DIR/addons/slot2_none.cpp"
    "$CORE_DIR/addons/slot2_rumblepak.cpp"
    "$CORE_DIR/addons/slot2_guitarGrip.cpp"
    "$CORE_DIR/addons/slot2_expMemory.cpp"
    "$CORE_DIR/addons/slot2_piano.cpp"
    "$CORE_DIR/addons/slot2_passme.cpp"
    "$CORE_DIR/addons/slot1_none.cpp"
    "$CORE_DIR/addons/slot1_r4.cpp"
    "$CORE_DIR/addons/slot1comp_mc.cpp"
    "$CORE_DIR/addons/slot1comp_rom.cpp"
    "$CORE_DIR/addons/slot1comp_protocol.cpp"
    "$CORE_DIR/addons/slot1_retail_mcrom.cpp"
    "$CORE_DIR/addons/slot1_retail_nand.cpp"
    "$CORE_DIR/addons/slot1_retail_auto.cpp"
    "$CORE_DIR/cheatSystem.cpp"
    "$CORE_DIR/texcache.cpp"
    "$CORE_DIR/rasterize.cpp"
    "$CORE_DIR/mic.cpp"
    "$CORE_DIR/driver.cpp"
    "$CORE_DIR/frontend/libretro/libretro.cpp"
    "$CORE_DIR/frontend/libretro/scrc32.cpp"
    "$CORE_DIR/addons/slot1_retail_mcrom_debug.cpp"
    "$CORE_DIR/utils/fsnitro.cpp"
    "$CORE_DIR/utils/task.cpp"
    "$CORE_DIR/common.cpp"
    "$CORE_DIR/utils/dlditool.cpp"
    "$CORE_DIR/version.cpp"
    "$CORE_DIR/utils/libfat/partition.cpp"
    "$CORE_DIR/utils/libfat/cache.cpp"
    "$CORE_DIR/utils/libfat/directory.cpp"
    "$CORE_DIR/utils/libfat/disc.cpp"
    "$CORE_DIR/utils/libfat/fatdir.cpp"
    "$CORE_DIR/utils/libfat/fatfile.cpp"
    "$CORE_DIR/utils/libfat/filetime.cpp"
    "$CORE_DIR/utils/libfat/file_allocation_table.cpp"
    "$CORE_DIR/utils/libfat/libfat.cpp"
    "$CORE_DIR/utils/libfat/libfat_public_api.cpp"
    "$CORE_DIR/utils/libfat/lock.cpp"
)

# C 源文件
SOURCES_C=(
    "$CORE_DIR/libretro-common/rthreads/rthreads.c"
    "$CORE_DIR/libretro-common/memmap/memalign.c"
    "$CORE_DIR/libretro-common/features/features_cpu.c"
    "$CORE_DIR/libretro-common/compat/compat_strl.c"
    "$CORE_DIR/libretro-common/compat/compat_strcasestr.c"
    "$CORE_DIR/libretro-common/compat/fopen_utf8.c"
    "$CORE_DIR/libretro-common/compat/compat_posix_string.c"
    "$CORE_DIR/libretro-common/file/retro_dirent.c"
    "$CORE_DIR/libretro-common/file/file_path.c"
    "$CORE_DIR/libretro-common/string/stdstring.c"
    "$CORE_DIR/libretro-common/encodings/encoding_utf.c"
    "$CORE_DIR/libretro-common/streams/file_stream.c"
    "$CORE_DIR/libretro-common/streams/file_stream_transforms.c"
    "$CORE_DIR/libretro-common/vfs/vfs_implementation.c"
)

# 编译 C++ 文件
echo "编译 C++ 源文件..."
OBJECTS_CXX=()
for src in "${SOURCES_CXX[@]}"; do
    if [ -f "$src" ]; then
        obj="$BUILD_DIR/$(basename ${src%.cpp}.o)"
        echo "  编译: $(basename $src)"
        $CXX $CXXFLAGS $INCDIR -c "$src" -o "$obj"
        OBJECTS_CXX+=("$obj")
    else
        echo "  警告: 文件不存在 - $src"
    fi
done

# 编译 C 文件
echo "编译 C 源文件..."
OBJECTS_C=()
for src in "${SOURCES_C[@]}"; do
    if [ -f "$src" ]; then
        obj="$BUILD_DIR/$(basename ${src%.c}.o)"
        echo "  编译: $(basename $src)"
        $CC $CFLAGS $INCDIR -c "$src" -o "$obj"
        OBJECTS_C+=("$obj")
    else
        echo "  警告: 文件不存在 - $src"
    fi
done

# 合并所有对象文件
ALL_OBJECTS=("${OBJECTS_CXX[@]}" "${OBJECTS_C[@]}")

# 创建 Framework 目录结构（iOS 使用浅层 bundle）
echo "创建 Framework 结构..."
FRAMEWORK_DIR="$BUILD_DIR/$FRAMEWORK_NAME"
rm -rf "$FRAMEWORK_DIR"
mkdir -p "$FRAMEWORK_DIR"

# 链接生成 dylib
echo "链接动态库..."
$CXX $ARCH_FLAGS $MIN_IOS_VERSION $SYSROOT_FLAGS \
    -dynamiclib \
    -install_name "@rpath/$FRAMEWORK_NAME/$TARGET_NAME" \
    -compatibility_version 1.0.0 \
    -current_version 1.0.0 \
    -o "$FRAMEWORK_DIR/$TARGET_NAME" \
    "${ALL_OBJECTS[@]}" \
    -framework Foundation \
    -framework CoreFoundation \
    -lc++ \
    -Wl,-dead_strip

# 创建 Info.plist（放在根目录）
echo "创建 Info.plist..."
cat > "$FRAMEWORK_DIR/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>English</string>
    <key>CFBundleExecutable</key>
    <string>desmume.libretro</string>
    <key>CFBundleIdentifier</key>
    <string>com.desmume.libretro.desmume</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>desmume.libretro</string>
    <key>CFBundlePackageType</key>
    <string>FMWK</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1.0.0</string>
    <key>CFBundleSignature</key>
    <string>????</string>
    <key>NSPrincipalClass</key>
    <string></string>
    <key>CFBundleSupportedPlatforms</key>
    <array>
        <string>iPhoneOS</string>
    </array>
    <key>MinimumOSVersion</key>
    <string>14.0</string>
</dict>
</plist>
EOF

# 代码签名（使用 ad-hoc 签名）
echo "代码签名..."
codesign --force --sign - "$FRAMEWORK_DIR/$TARGET_NAME"

# 验证
echo ""
echo "================================================"
if [ -f "$FRAMEWORK_DIR/$TARGET_NAME" ]; then
    echo "✅ 构建成功!"
    echo "================================================"
    echo "输出文件: $FRAMEWORK_DIR"
    echo ""
    echo "Framework 信息:"
    ls -lh "$FRAMEWORK_DIR/$TARGET_NAME"
    echo ""
    echo "架构信息:"
    file "$FRAMEWORK_DIR/$TARGET_NAME"
    echo ""
    echo "符号检查:"
    nm -g "$FRAMEWORK_DIR/$TARGET_NAME" | grep "retro_" | head -5
    echo "..."
    echo ""
    echo "下一步:"
    echo "1. 将 $FRAMEWORK_NAME 复制到 RetroArch 的 frameworks 目录"
    echo "2. 在 RetroArch 中加载 DeSmuME 核心"
else
    echo "❌ 构建失败!"
    echo "================================================"
    echo "请检查上面的错误信息"
    exit 1
fi