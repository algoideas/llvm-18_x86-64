# llvm-18_x86-64

LLVM / Clang **18.1.8** 的 x86_64 Linux 预编译发行版（prebuilt installation tree），开箱即用，无需自行编译。适用于：

- 本地开发 / CI 环境中直接使用 `clang`、`clang++`、`lld`、`clangd`、`clang-tidy` 等工具链；
- 作为 CMake / 构建系统的 `CMAKE_PREFIX_PATH` 或 `LLVM_DIR` 依赖；
- OpenHarmony、交叉编译等第三方工具链依赖场景。

> 版本：`clang version 18.1.8`，目标平台 `x86_64-unknown-linux-gnu`，线程模型 posix。
> 仅适用于 **x86_64 Linux**，不支持其它架构 / 操作系统。

## 分发方式

本仓库采用**分离分发**策略：

- **Git 仓库**（本仓库）：包含所有小文件（<10MB），共 7925 个文件，约 950MB
  - 头文件（`include/`）
  - CMake 配置文件（`lib/cmake/`）
  - 脚本和辅助文件（`libexec/`、`share/`）
  - 符号链接（`bin/` 中的链接）
  
- **大文件**（~6.1GB，91 个文件）：通过 `download-large-files.sh` 脚本从镜像源下载
  - `bin/` 中的可执行文件（`clang`、`lld`、`lldb`、`flang-new` 等）
  - `lib/` 中的静态库和共享库（`libclang*.a`、`libLLVM*.so` 等）

**原因**：GitHub 免费账户的 LFS 存储配额有限（1GB），且当前网络环境无法直连 AWS S3（LFS 上传端点），因此大文件改用脚本分发。

## 目录结构

| 目录 | 说明 | Git 中 | 需下载 |
| --- | --- | --- | --- |
| `bin/` | 可执行工具：`clang`、`lld`、`lldb`、`flang-new`、`mlir-opt`、`llvm-*` 系列、`clangd`、`clang-tidy` 等 | 符号链接 | ✅ 大文件 |
| `include/` | C / C++ 头文件：`clang/`、`llvm/`、`mlir/`、`flang/` 等 | ✅ | - |
| `lib/` | 库文件：静态库、共享库、`cmake/` 配置、`clang/` 插件等 | cmake 配置、小库 | ✅ 大文件 |
| `libexec/` | 辅助脚本：`ccc-analyzer`、`intercept-*` 等 | ✅ | - |
| `share/` | 编辑器集成：`clang-format.el`、`clang-tidy-diff.py` 等 | ✅ | - |

## 快速开始

### 1. 克隆仓库

```bash
git clone git@github.com:algoideas/llvm-18_x86-64.git
cd llvm-18_x86-64
```

### 2. 下载大文件（必需）

大文件（~6.1GB）需要通过下载脚本获取：

```bash
# 方法 1：使用默认镜像（需修改脚本中的 BASE_URL）
./download-large-files.sh

# 方法 2：指定镜像地址
BASE_URL=https://your-mirror.com/llvm-18 ./download-large-files.sh
```

**配置镜像源**：

编辑 `download-large-files.sh`，修改 `BASE_URL` 为你的文件存储地址：

```bash
# 示例：阿里云 OSS
BASE_URL="https://your-bucket.oss-cn-hangzhou.aliyuncs.com/llvm-18"

# 示例：腾讯云 COS
BASE_URL="https://your-bucket.cos.ap-beijing.myqcloud.com/llvm-18"

# 示例：AWS S3
BASE_URL="https://s3.amazonaws.com/your-bucket/llvm-18"

# 示例：自建服务器
BASE_URL="https://your-server.com/files/llvm-18"
```

将 91 个大文件按原目录结构上传到镜像源即可。

### 3. 直接使用工具链

```bash
export PATH=$PWD/bin:$PATH

clang --version          # 应输出 clang version 18.1.8
echo 'int main(){return 0;}' > t.c && clang t.c -o t && ./t
```

### 4. 在 CMake 项目中使用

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

## 注意事项

- 本仓库为**预编译产物**，不包含 LLVM 源码；如需修改源码请从 [llvm-project](https://github.com/llvm/llvm-project) 的 `llvm-project/release/18.x` 分支自行编译。
- **必须先运行 `download-large-files.sh` 下载大文件**，否则 `bin/` 中的工具无法运行。
- `bin/` 下可执行文件已带可执行权限；若从某些方式导出丢失权限，可执行 `chmod +x bin/*` 修复。
- 下载脚本支持断点续传，失败的文件可重新运行脚本重试。

## 大文件清单

完整的大文件清单（91 个文件，6.1GB）见 `download-large-files.sh` 中的 `LARGE_FILES` 数组。

主要包含：
- **bin/**：`clang-18`、`lld`、`lldb`、`flang-new`、`mlir-opt`、`llvm-bolt`、`clang-tidy`、`clangd` 等
- **lib/**：`libclang*.a`、`libLLVM*.a`、`libFortran*.a`、`libclang-cpp.so.18.1`、`liblldb.so.18.1.8` 等

## 替代方案

如果无法使用下载脚本，也可以：

1. **从 LLVM 官方下载预编译包**：访问 [LLVM 官方发布页面](https://releases.llvm.org/download.html) 下载 18.1.8 版本的 x86_64 Linux 预编译包。

2. **自行编译**：从源码编译 LLVM 18.1.8（耗时较长，约 1-2 小时）。

3. **使用 Docker 镜像**：搜索社区提供的 LLVM 18 Docker 镜像。