///|
/// A source of the current time, in milliseconds.
///
/// `MemoryCache` reads time only through this trait, so expiry can be tested
/// without waiting for a real clock to move.
pub(open) trait Clock {
  /// Milliseconds since an epoch fixed by the implementation; only differences
  /// are used.
  fn now_millis(Self) -> Int64
}

///|
/// A clock that moves only when told to.
///
/// Use it in tests to make a `MemoryCache` entry expire at a chosen moment.
pub struct ManualClock {
  priv mut now : Int64
}

///|
/// A clock reading `start` milliseconds.
pub fn ManualClock::new(start : Int64) -> ManualClock {
  { now: start, }
}

///|
/// Move the clock forward by `millis`.
pub fn ManualClock::advance(self : ManualClock, millis : Int64) -> Unit {
  self.now = self.now + millis
}

///|
pub impl Clock for ManualClock with fn now_millis(self) {
  self.now
}

///|
/// A clock backed by the platform's time source.
pub struct SystemClock {}

///|
/// A clock reading the platform's current time.
pub fn SystemClock::new() -> SystemClock {
  SystemClock::{ }
}

///|
pub impl Clock for SystemClock with fn now_millis(_self) {
  @env.now().reinterpret_as_int64()
}
