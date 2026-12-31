///|
#derive(Eq, Debug)
pub(all) enum FormPhase {
  Idle
  Submitting
  Succeeded
  Failed
  Cancelled
}

///|
#derive(Debug)
pub(all) enum FormAction[Values] {
  SetValues(Values)
  Submit
  Cancel
  Reset
  Retry
}

///|
pub struct FormState[Values, Output] {
  values : Values
  field_errors : Map[String, String]
  phase : FormPhase
  result : Output?
  error : Error?
}

///|
pub fn[Values, Output] FormState::values(
  self : FormState[Values, Output],
) -> Values {
  self.values
}

///|
pub fn[Values, Output] FormState::field_errors(
  self : FormState[Values, Output],
) -> Map[String, String] {
  self.field_errors
}

///|
pub fn[Values, Output] FormState::phase(
  self : FormState[Values, Output],
) -> FormPhase {
  self.phase
}

///|
pub fn[Values, Output] FormState::result(
  self : FormState[Values, Output],
) -> Output? {
  self.result
}

///|
pub fn[Values, Output] FormState::error(
  self : FormState[Values, Output],
) -> Error? {
  self.error
}

///|
pub impl[Values : Eq, Output : Eq] Eq for FormState[Values, Output] with fn equal(
  a,
  b,
) {
  a.values == b.values &&
  a.field_errors == b.field_errors &&
  a.phase == b.phase &&
  a.result == b.result &&
  (match (a.error, b.error) {
    (None, None) => true
    (Some(a), Some(b)) => physical_equal(a, b)
    _ => false
  })
}

///|
pub extend FormState with Eq::{equal, not_equal}

///|
priv struct Model[Values, Output] {
  initial : Values
  state : FormState[Values, Output]
  active : Ref[Unit]?
  last_values : Values?
}

///|
impl[Values : Eq, Output : Eq] Eq for Model[Values, Output] with fn equal(a, b) {
  a.initial == b.initial &&
  a.state == b.state &&
  (match (a.active, b.active) {
    (None, None) => true
    (Some(a), Some(b)) => physical_equal(a, b)
    _ => false
  }) &&
  a.last_values == b.last_values
}

///|
pub type Validator[Values] = (Values) -> Result[Values, Map[String, String]]

///|
pub type Submitter[Values, Output] = (
  Values,
  @minimoon.Emit[Result[Output, Error]],
) -> @minimoon.Cmd
