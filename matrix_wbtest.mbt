///|
test "all three-attempt traces over two outcomes, rejection and three keys" {
  let statuses = ["ok", "unknown", "rejected"]
  let keys = ["", "x", "y"]
  for i in 0..<729 {
    let ids = [i / 81, i / 9 % 9, i % 9]
    let mut input = ""
    let active : Array[Int32] = []
    for index, id in ids {
      let status = statuses[id / 3]
      let key = keys[id % 3]
      input += "{\"status\":\"\{status}\",\"key\":\"\{key}\"}\n"
      if status != "rejected" {
        active.push(index)
      }
    }
    if active.length() < 2 {
      assert_eq(audit(input), "NO_RETRY_RISK")
    } else {
      let first = active[0]
      let state = statuses[ids[first] / 3]
      let a = ids[first] % 3
      let mut expected = ""
      for j in 1..<active.length() {
        let last = active[j]
        let b = ids[last] % 3
        let tag = if a * b == 0 {
          "MISSING_KEY"
        } else if a != b {
          "KEY_CHANGED"
        } else {
          "KEY_REUSED"
        }
        expected = "\{tag} after=\{state} lines=\{first+1},\{last+1}"
        if tag != "KEY_REUSED" {
          break
        }
      }
      assert_eq(audit(input), expected)
    }
  }
}
