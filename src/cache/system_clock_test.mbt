///|
test "the system clock reports milliseconds rather than seconds" {
  let now = @cache.Clock::now_millis(@cache.SystemClock::new())
  assert_true(now > 1_700_000_000_000L)
}

///|
test "the system clock reports milliseconds rather than microseconds" {
  let now = @cache.Clock::now_millis(@cache.SystemClock::new())
  assert_true(now < 96_406_502_400_000L)
}

///|
test "consecutive readings of the system clock do not go backwards under normal conditions" {
  let clock = @cache.SystemClock::new()
  let first = @cache.Clock::now_millis(clock)
  let second = @cache.Clock::now_millis(clock)
  assert_true(second >= first)
}
