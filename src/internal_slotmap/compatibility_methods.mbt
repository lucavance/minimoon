// Preserve the method API previously attached implicitly by trait implementations.

///|
pub extend Id with Compare::{
  lt as op_lt,
  le as op_le,
  ge as op_ge,
  compare,
  gt as op_gt,
}

///|
pub extend Id with Eq::{not_equal, equal}

///|
pub extend Id with Hash::{hash, hash_combine}
