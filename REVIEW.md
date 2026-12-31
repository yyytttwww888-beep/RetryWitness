# 本地验证与发布前检查

## 历史基线（下述输出与 TESTS.txt 对应初版 dcc088a，后续行为以算法文档和脚本为准）
2026-12-30，Linux，使用先前在工作区独立安装的官方默认工具链。本次未重装。TESTS.txt 按 README 的命令顺序收录输出，仅替换本地绝对路径。moon check、moon build 成功。moon test 的五例覆盖空白、字段类型、未知状态、末尾损坏优先及空行计数。verify.sh 的四个入口样本见算法表，全部通过。

practice.sh 五次断言依次验证换回原键、第三次换键仍保留首次结果、损坏第三行优先、空串、第二次明确拒绝仍比较。全部通过，包括 INVALID 输出时程序也能正常退出。脚本用字符串断言使不匹配返回非零。未验证 Windows、JS、Native、性能或真实服务端行为。

## 代码和许可
- 检查原型的源码、测试、样本及 MIT LICENSE。练习脚本与本套文档为新增的 AI 辅助材料，未修改判定代码。pkg.generated.mbti 属于生成文件，不需要随包分发。
- moon.mod 未声明外部依赖，moon.pkg 仅显式导入 moonbitlang/core/env 和 moonbitlang/core/json。检查实装 lib/core/LICENSE 为 Apache-2.0。没有复制标准库源码、工具链或构建产物。脚本调用系统 shell 工具，不捆绑其代码。若改为分发二进制，另查运行时、依赖许可正文及 NOTICE 要求。
- MIT 文件署名 RetryWitness contributors。公开前由实际维护者确认版权、署名与使用权限。未做完整来源取证或法律审查。

## GitHub CI 待办
未配置工作流，未运行 GitHub Actions。以下均未完成。
- [ ] 获得授权并确认免费额度后，在 Linux 干净环境设置只读 contents 权限，固定检出动作版本与工具链来源，核验下载。不注入密钥。
- [ ] 在 push 和 pull request 上记录 moon version --all，执行 sh verify.sh 与 sh practice.sh，任一失败阻止通过。用临时错误预期验证失败路径。
- [ ] 检查日志和产物不含敏感输入，保留实际运行链接与提交号。

## 公开或发布前待办
- [ ] 单独审查将公开的全部历史、邮箱、远端、隐藏文件、样本、环境变量与密钥。记录真实已有基础，保留私有原件。确认实际提交人身份，不回填日期。
- [ ] 复核第三方许可和署名。核对模块名 local/retrywitness 及发布清单，排除构建目录和私有材料。
- [ ] 在第二台干净机器按 README 重跑，核对输出、版本和已知限制，记录失败与修复。
- [ ] 经所有者明确授权后再决定公开和发行。此版本未发布 Release 或 Mooncakes 包。

## 来源
本次导入保留赛前原型源码，未导入早期私有工作区历史。代码、测试和文档由 Codex 辅助生成。问题背景参考 https://github.com/agno-agi/agno/issues/10366 和 https://github.com/microsoft/agent-framework/issues/9204 ，未复制其实现或日志。
