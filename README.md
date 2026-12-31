# RetryWitness 单链原型操作手册
 
这是报名前的单链验证原型，由 Codex 辅助编写源码、合成样本、测试和文档。它在一条写操作轨迹中检查后续非拒绝重试是否缺少幂等键或更换了键。未经过赛事验收。

在 Linux 上用 POSIX shell、cat、sed 和 MoonBit 默认 Wasm 后端运行。仅使用合成数据。命令行参数可能对其他进程可见，且长度受系统限制。

## 安装与复现
若已有 moon，直接进入第二段。在项目外的空目录下载安装器，先阅读脚本并核对来源 https://cli.moonbitlang.com/install/unix.sh 。以下采用独立安装目录，保留当前终端环境。默认下载随时间变化，具体实测版本见 TESTS.txt。

~~~sh
curl -fsSL https://cli.moonbitlang.com/install/unix.sh -o install.sh
export MOON_HOME="$PWD/.moon"
bash install.sh
export PATH="$MOON_HOME/bin:$PATH"
~~~

进入解压后含 moon.mod 的目录。verify.sh 依次检查、测试、构建并比对四个样本的完整输出。

~~~sh
moon version --all
sh verify.sh
moon run . -- "$(cat fixtures/drift.jsonl)"
sh practice.sh
~~~

单独运行 drift 应看到 KEY_CHANGED after=unknown lines=1,2。外层双引号使全部行成为同一个参数。传入文件名会被当作 JSON 解析。若显示 Usage，检查参数数量和引号。若找不到 moon，请检查当前终端的 PATH。

## 输入
一个参数对应同一逻辑写操作，按实际尝试顺序排列。每行一个 JSON 对象，两个必填字段均为字符串，其他字段忽略。空白行跳过但占行号。

~~~jsonl
{"status":"unknown","key":"a"}
{"status":"ok","key":"b"}
~~~

status 取 ok（已确认）、unknown（是否写入未知）或 rejected（确定未执行）。key 是幂等键，空串或纯空白表示未提供，省略字段则格式错误。键区分大小写，不去除前后空格。

## 自己动手
先读 fixtures/drift.jsonl，预测把第二个键改成 a 后的结果。运行下列命令，只改变传入的文本，保留文件原样。

~~~sh
moon run . -- "$(sed 's/"b"/"a"/' fixtures/drift.jsonl)"
~~~

应看到 KEY_REUSED。再打开 practice.sh，对照第二例追加的第三行。为何这次输出 1,3？在 main.mbt 找到 result 的赋值条件。可在个人练习副本里把第二例预期改为 KEY_REUSED，重跑观察断言失败，恢复原值再跑。增加用例时先写输入和预期，再单独运行脚本。

算法、误报边界见 ALGORITHM.md。测试和公开前检查见 REVIEW.md。MoonBit 核心无文件读取接口、跨操作关联、基线比较或机器可读门控。请勿直接把 CLI 的成功退出解释为安全。

参数数量错误或输入无效时退出 2，合法输入退出 0，包括有风险的情况。

小样本入口可用 sh sample.sh fixtures/drift.jsonl。包装脚本使用 wc 检查文件不超过 32768 字节，拒绝目录或不可读文件。它仍将文本放入参数，仅适合静态合成 UTF-8 样本，不能用于秘密数据。

完整本地复查执行 sh preflight.sh。先检查样本及关键文件存在且非空，再构建、运行测试并校验零参数和多参数行为。此脚本未在托管 CI 运行。
