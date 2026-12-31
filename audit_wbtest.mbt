///|
test "empty" {
  inspect(audit("  \r\n"), content="INVALID empty")
}

///|
test "wrong type" {
  inspect(
    audit(
      (
        #|{"status":"ok","key":42}
      ),
    ),
    content="INVALID line=1",
  )
}

///|
test "unknown status" {
  inspect(
    audit(
      (
        #|{"status":"maybe","key":"x"}
      ),
    ),
    content="INVALID line=1",
  )
}

///|
test "invalid suffix wins" {
  inspect(
    audit(
      (
        #|{"status":"ok","key":"x"}
        #|{"status":"ok","key":"y"}
        #|{
      ),
    ),
    content="INVALID line=3",
  )
}

///|
test "physical lines" {
  inspect(
    audit(
      (
        #|{"status":"ok","key":"x"}
        #|
        #|{"status":"ok","key":"y"}
      ),
    ),
    content="KEY_CHANGED after=ok lines=1,3",
  )
}
