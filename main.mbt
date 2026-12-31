///|
fn audit(input : String) -> String {
  let mut prior : (String, String, Int32)? = None
  let mut result = "NO_RETRY_RISK"
  let mut line = 0
  let mut seen = false
  for row in input.split("\n") {
    line += 1
    if row.trim().is_empty() {
      continue
    }
    let event = @json.parse(row.to_owned()) catch {
      _ => return "INVALID line=\{line} reason=json"
    }
    match event {
      { "status": String(status), "key": String(key), .. } => {
        if status != "ok" && status != "unknown" && status != "rejected" {
          return "INVALID line=\{line} reason=status"
        }
        seen = true
        if status == "rejected" {
          continue
        }
        match prior {
          Some((state, old, first)) =>
            if result == "NO_RETRY_RISK" || result.has_prefix("KEY_REUSED") {
              let tag = if old.trim().is_empty() || key.trim().is_empty() {
                "MISSING_KEY"
              } else if old == key {
                "KEY_REUSED"
              } else {
                "KEY_CHANGED"
              }
              result = "\{tag} after=\{state} lines=\{first},\{line}"
            }
          None => prior = Some((status, key, line))
        }
      }
      _ => return "INVALID line=\{line} reason=schema"
    }
  }
  if seen {
    result
  } else {
    "INVALID empty"
  }
}

///|
fn main {
  match @env.args() {
    [_, input] => {
      let report = audit(input)
      println(report)
      if report.has_prefix("INVALID") {
        @env.exit(2)
      }
    }
    _ => {
      println("Usage: pass one synthetic JSONL string")
      @env.exit(2)
    }
  }
}
