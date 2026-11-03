# 实验一：利用流式套接字编写聊天程序

已提供 Windows x64 可执行程序，可直接按下文运行，无需先编译。

## 编译（Windows x64，可选）

安装 Visual Studio 2019/2022 C++ Build Tools，在本目录打开 PowerShell，执行：

```powershell
.\build.ps1
```

生成 `bin/chat_server.exe` 和 `bin/chat_client.exe`。程序使用 C++17、基础 Winsock API 和标准线程，链接 `ws2_32.lib`。

## 运行

在一个终端启动服务器：

```powershell
.\bin\chat_server.exe 127.0.0.1 9001
```

在另外的终端分别启动客户端：

```powershell
.\bin\chat_client.exe 127.0.0.1 9001 小明
.\bin\chat_client.exe 127.0.0.1 9001 Alice
.\bin\chat_client.exe 127.0.0.1 9001 小红
```

直接输入中英文文字并回车可群聊；`/msg Alice 你好 Hello` 可私聊；`/list` 查看在线用户；`/help` 查看帮助；`/quit` 正常退出。服务器输入 `/quit` 可通知所有客户端并停止服务。

昵称为 1–32 个 UTF-8 字节，不含空格或 `/`；正文最多 4096 字节，最多支持 64 个并发会话。建议使用 Windows Terminal 及支持中文的字体。

跨主机时，将服务器监听地址和客户端目标地址改为服务器的局域网 IPv4，并允许相应端口通过防火墙。

## 文件结构

- `src/common.hpp`：协议分帧、UTF-8 校验、收发函数与控制台输入。
- `src/server.cpp`：多线程服务器、群聊、私聊及会话管理。
- `src/client.cpp`：客户端收发及命令处理。
- `bin/`：服务器和客户端可执行程序。
- `PROTOCOL.md`：协议格式、消息语义及连接时序。
- `tests/`：功能测试及抓包脚本。
- `evidence/`：测试结果、日志与抓包记录。

## 测试

在本目录运行 `python tests/integration.py` 可复核聊天功能，需要 Python 3。该脚本会启动真实的聊天程序，并更新 `evidence/` 中的测试结果。
已有测试覆盖中英文群聊、私聊隔离、拆包粘包、正常退出、异常连接、多人并发与连接容量。
