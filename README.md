# llvm-18_x86-64

LLVM / Clang **18.1.8** 的 x86_64 Linux 预编译发行版（prebuilt installation tree），开箱即用，无需自行编译。适用于：

- 本地开发 / CI 环境中直接使用 `clang`、`clang++`、`lld`、`clangd`、`clang-tidy` 等工具链；
- 作为 CMake / 构建系统的 `CMAKE_PREFIX_PATH` 或 `LLVM_DIR` 依赖；
- OpenHarmony、交叉编译等第三方工具链依赖场景。

> 版本：`clang version 18.1.8`，目标平台 `x86_64-unknown-linux-gnu`，线程模型 posix。
> 仅适用于 **x86_64 Linux**，不支持其它架构 / 操作系统。

## 目录结构

| 目录 | 说明 |
| --- | --- |
| `bin/` | 可执行工具：`clang` / `clang++` / `clang-18`、`lld` / `ld.lld` / `wasm-ld`、`lldb`、`flang-new`（Fortran）、`mlir-opt` 等 MLIR 工具、`llvm-*` 系列工具（`opt`、`llc`、`llvm-config`、`llvm-ar`、`llvm-nm`、`llvm-objdump` 等）、`clangd`、`clang-tidy`、`clang-format`、`bugpoint`、`llvm-bolt`、`scan-build` 等 |
| `include/` | C / C++ 头文件：`clang/`、`clang-c/`、`llvm/`、`mlir/`、`flang/` 等，供开发基于 LLVM 的程序使用 |
| `lib/` | 库文件：静态库（`libclang*.a`、`libLLVM*`、`libFortran*.a` 等）、共享库（`libclang-cpp.so.18.1`、`liblldb.so.18.1.8`、`libLTO.so.18.1` 等）、`cmake/`（CMake 配置文件：`llvm`、`clang`、`lld`、`mlir`、`flang`、`openmp`、`polly`）、`clang/` 插件等 |
| `libexec/` | 辅助脚本：`ccc-analyzer`、`analyze-cc`、`intercept-*` 等（供 `scan-build` 使用） |
| `share/` | 编辑器集成与辅助脚本：`clang/`（`clang-format.el`、`clang-format.py`、`clang-tidy-diff.py` 等）、`opt-viewer/` 等 |

`bin/` 中部分条目为符号链接（如 `clang` → `clang-18`、`clang++` → `clang`），克隆后由 Git 自动还原，无需额外处理。

## 快速开始

### 1. 克隆（需要 Git LFS）

本仓库的大文件（单个超过 10 MB 的二进制库与可执行文件，共 91 个）通过 **Git LFS** 管理，克隆前请先安装并初始化 Git LFS：

```bash
# 安装 git-lfs（示例）
#   Debian/Ubuntu: sudo apt install git-lfs
#   CentOS/RHEL:   sudo yum install git-lfs
#   macOS:         brew install git-lfs

git lfs install          # 全局初始化一次即可
git clone git@gitee.com:algoideas/llvm-18_x86-64.git
cd llvm-18_x86-64
git lfs pull        # 若克隆时未自动拉取 LFS 文件，手动执行
```

未安装 Git LFS 时，大文件会被克隆成约 130 字节的指针文本文件，运行会报错；执行 `git lfs pull` 即可修复。

### 2. 直接使用工具链

```bash
export PATH=$PWD/bin:$PATH

clang --version          # 应输出 clang version 18.1.8
echo 'int main(){return 0;}' > t.c && clang t.c -o t && ./t
```

### 3. 在 CMake 项目中使用

```bash
cmake -B build -S . \
  -DCMAKE_PREFIX_PATH=$PWD \
  -DClang_DIR=$PWD/lib/cmake/clang \
  -DLLVM_DIR=$PWD/lib/cmake/llvm
```

或使用 `llvm-config` 获取编译 / 链接参数：

```bash
bin/llvm-config --cxxflags    # 头文件与编译选项
bin/llvm-config --ldflags     # 链接选项
bin/llvm-config --libs        # 默认链接的 LLVM 库
```

## Git LFS 说明

- `.gitattributes` 中为每个大于 10 MB 的文件显式声明了 `filter=lfs` 规则；
- 新增大文件时，请在 `.gitattributes` 中追加对应条目（`git lfs track <file>` 可自动生成），否则大文件会以普通 blob 进入 Git 历史；
- 查看当前被 LFS 管理的文件：`git lfs ls-files`；
- 检查文件是否走了 LFS：`git check-attr filter -- <file>`。

## 注意事项

- 本仓库为**预编译产物**，不包含 LLVM 源码；如需修改源码请从 [llvm-project](https://github.com/llvm/llvm-project) 的 `llvm-project/release/18.x` 分支自行编译。
- 仓库总体积约 7 GB（其中约 6.9 GB 由 LFS 承载），首次克隆耗时较长，请耐心等待。
- `bin/` 下可执行文件已带可执行权限；若从某些方式导出丢失权限，可执行 `chmod +x bin/*` 修复。