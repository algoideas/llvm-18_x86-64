#!/bin/bash
# download-large-files.sh
# 下载 LLVM/Clang 18.1.8 x86_64 预编译包的大文件（~6.1GB）
#
# 使用方法：
#   1. 将大文件上传到对象存储（OSS/COS/S3）或文件服务器
#   2. 修改下方 BASE_URL 为你的存储地址
#   3. 运行: ./download-large-files.sh
#
# 大文件清单：91 个文件，共 6.1GB
# - bin/ 中的可执行文件（clang, lld, lldb, flang, mlir 等）
# - lib/ 中的静态库和共享库

set -e

# ============================================
# 配置：修改为你的文件存储 base URL
# 例如：
#   - 阿里云 OSS: https://your-bucket.oss-cn-hangzhou.aliyuncs.com/llvm-18
#   - 腾讯云 COS: https://your-bucket.cos.ap-beijing.myqcloud.com/llvm-18
#   - AWS S3: https://s3.amazonaws.com/your-bucket/llvm-18
#   - 自建服务器: https://your-server.com/files/llvm-18
# ============================================
BASE_URL="${BASE_URL:-https://example.com/llvm-18}"

# 大文件清单（91 个文件）
LARGE_FILES=(
    "bbc"
    "bugpoint"
    "c-index-test"
    "clang-18"
    "clang-change-namespace"
    "clang-check"
    "clangd"
    "clang-doc"
    "clang-extdef-mapping"
    "clang-include-cleaner"
    "clang-include-fixer"
    "clang-linker-wrapper"
    "clang-move"
    "clang-query"
    "clang-refactor"
    "clang-rename"
    "clang-reorder-fields"
    "clang-repl"
    "clang-scan-deps"
    "clang-tidy"
    "dsymutil"
    "find-all-symbols"
    "fir-opt"
    "flang-new"
    "libclangARCMigrate.a"
    "libclangAST.a"
    "libclangBasic.a"
    "libclangCodeGen.a"
    "libclang-cpp.so.18.1"
    "libclangDaemon.a"
    "libclangSema.a"
    "libclang.so.18.1.8"
    "libclangStaticAnalyzerCheckers.a"
    "libFortranEvaluate.a"
    "libFortranLower.a"
    "libFortranParser.a"
    "libFortranRuntime.a"
    "libFortranSemantics.a"
    "liblldb.so.18.1.8"
    "libLLVMAMDGPUCodeGen.a"
    "libLLVMCodeGen.a"
    "libLTO.so.18.1"
    "libMLIRLinalgDialect.a"
    "libMLIRLLVMDialect.a"
    "libMLIRSPIRVDialect.a"
    "libMLIRTestDialect.a"
    "libomptarget.devicertl.a"
    "libomptarget.rtl.amdgpu.so.18.1"
    "libomptarget.rtl.cuda.so.18.1"
    "libomptarget.rtl.x86_64.so.18.1"
    "llc"
    "lld"
    "lldb-instr"
    "lldb-server"
    "lli"
    "llvm-ar"
    "llvm-bolt"
    "llvm-bolt-heatmap"
    "llvm-cfi-verify"
    "llvm-c-test"
    "llvm-debuginfo-analyzer"
    "llvm-dwarfdump"
    "llvm-dwarfutil"
    "llvm-dwp"
    "llvm-exegesis"
    "llvm-extract"
    "llvm-gsymutil"
    "llvm-jitlink"
    "llvm-libtool-darwin"
    "llvm-lipo"
    "llvm-lto"
    "llvm-lto2"
    "llvm-mc"
    "llvm-mca"
    "llvm-ml"
    "llvm-nm"
    "llvm-objdump"
    "llvm-profgen"
    "llvm-reduce"
    "llvm-rtdyld"
    "mlir-cpu-runner"
    "mlir-lsp-server"
    "mlir-opt"
    "mlir-query"
    "mlir-reduce"
    "mlir-translate"
    "modularize"
    "opt"
    "pp-trace"
    "sancov"
    "tco"
)

# 文件路径映射（bin/ 或 lib/）
declare -A FILE_PATHS
for f in "${LARGE_FILES[@]}"; do
    case "$f" in
        lib*.a|lib*.so*)
            FILE_PATHS[$f]="lib/$f"
            ;;
        *)
            FILE_PATHS[$f]="bin/$f"
            ;;
    esac
done

echo "=========================================="
echo "LLVM/Clang 18.1.8 大文件下载脚本"
echo "=========================================="
echo "Base URL: $BASE_URL"
echo "Files: ${#LARGE_FILES[@]} (total ~6.1GB)"
echo "=========================================="
echo ""

# 检查依赖
if ! command -v wget &> /dev/null && ! command -v curl &> /dev/null; then
    echo "错误：需要安装 wget 或 curl"
    exit 1
fi

DOWNLOADER=""
if command -v wget &> /dev/null; then
    DOWNLOADER="wget"
else
    DOWNLOADER="curl"
fi

# 下载函数
download_file() {
    local filename="$1"
    local filepath="$2"
    local url="$BASE_URL/$filepath"
    local output="$filepath"
    
    echo "下载: $filepath"
    mkdir -p "$(dirname "$output")"
    
    if [ "$DOWNLOADER" = "wget" ]; then
        wget -q --show-progress -O "$output" "$url" || {
            echo "警告：下载失败 $url"
            return 1
        }
    else
        curl -L -o "$output" --progress-bar "$url" || {
            echo "警告：下载失败 $url"
            return 1
        }
    fi
    
    # 设置可执行权限（仅 bin/ 下的文件）
    if [[ "$filepath" == bin/* ]]; then
        chmod +x "$output"
    fi
    
    return 0
}

# 主下载循环
SUCCESS_COUNT=0
FAIL_COUNT=0

for filename in "${LARGE_FILES[@]}"; do
    filepath="${FILE_PATHS[$filename]}"
    if download_file "$filename" "$filepath"; then
        ((SUCCESS_COUNT++))
    else
        ((FAIL_COUNT++))
    fi
done

echo ""
echo "=========================================="
echo "下载完成"
echo "成功: $SUCCESS_COUNT"
echo "失败: $FAIL_COUNT"
echo "=========================================="

if [ $FAIL_COUNT -gt 0 ]; then
    echo "提示：失败的文件可以重新运行脚本重试"
    exit 1
fi

echo "所有大文件下载成功！"
echo "现在可以正常使用 LLVM/Clang 工具链了。"