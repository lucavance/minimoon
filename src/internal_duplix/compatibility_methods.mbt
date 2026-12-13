// Preserve the method API previously attached implicitly by trait implementations.

///|
pub extend DirtyFlag with Compare::{
  lt as op_lt,
  le as op_le,
  ge as op_ge,
  compare,
  gt as op_gt,
}

///|
pub extend DirtyFlag with Eq::{not_equal, equal}

///|
pub extend Node with Compare::{
  lt as op_lt,
  le as op_le,
  ge as op_ge,
  compare,
  gt as op_gt,
}

///|
pub extend Node with Eq::{not_equal, equal}
