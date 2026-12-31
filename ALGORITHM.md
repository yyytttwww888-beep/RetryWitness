# 从参数到判定

main 用 core/env 取参数。默认 Wasm 下匹配程序名和一个输入，否则打印 Usage。audit 是纯文本函数，core/json 解析每个非空行，模式匹配校验对象和字段类型。

1. seen 记录是否读到合法对象。prior 为空时跳过所有明确拒绝，遇到首个 ok 或 unknown 就保存状态、键和物理行号。
2. prior 已存在时，下一条有效记录就是比较对象。任一键为空输出 MISSING_KEY，否则相等输出 KEY_REUSED，不同输出 KEY_CHANGED。after 指前一次状态，lines 是两条证据行号。
3. 首次比较结果锁定。后续合法记录不再影响标签，任何格式错误立即返回 INVALID line=N。无有效行且无解析错误时返回 INVALID empty。有效但未形成比较对时返回 NO_RETRY_RISK。

| 样本 | 首条 → 次条 | 解释 |
|---|---|---|
| drift | unknown a → ok b | 换键，第一次可能已写入 |
| replay | ok 空 → ok 空 | 缺少幂等键 |
| reuse | unknown a → ok a | 键复用，服务端去重能力未知 |
| rejected | rejected a → ok b | 首行未执行，第二行才建立 prior |

第二次即使被明确拒绝也会比较键。这反映尝试行为，可能高估实际风险。第三次换键也可能被前两次复用掩盖。混入不同操作会误配，程序无法自动识别。任何输出都不能证明发生了重复写入。

按输入长度线性扫描，假设解析成本与文本长度成正比。记录的状态数量固定，整个输入及当前 JSON 对象驻留内存。没有做超长行或深嵌套基准。
