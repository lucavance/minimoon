///|
test "form validation blocks submission and reset restores initial values" {
  let submitted : Ref[Int32] = Ref(0)
  let submit = (value : Int32, done : @minimoon.Emit[Result[Int32, Error]]) => {
    submitted.val += 1
    done(Ok(value * 2))
  }
  let validate = (value : Int32) => {
    if value > 0 {
      Ok(value)
    } else {
      Err({ "value": "must be positive" })
    }
  }
  let model : Model[Int32, Int32] = {
    initial: 0,
    state: {
      values: 0,
      field_errors: Map([]),
      phase: Idle,
      result: None,
      error: None,
    },
    active: None,
    last_values: None,
  }
  let emit = @minimoon.Emit(_ => @minimoon.none)
  let (invalid, _) = update(model, Action(Submit), emit, validate, submit)
  assert_eq(submitted.val, 0)
  assert_eq(invalid.state.phase, Failed)
  assert_eq(invalid.state.field_errors.get("value"), Some("must be positive"))
  let (changed, _) = update(model, Action(SetValues(2)), emit, validate, submit)
  let (submitted_model, _) = update(
    changed,
    Action(Submit),
    emit,
    validate,
    submit,
  )
  assert_eq(submitted.val, 1)
  assert_eq(submitted_model.state.phase, Submitting)
  let (reset, _) = update(
    submitted_model,
    Action(Reset),
    emit,
    validate,
    submit,
  )
  assert_eq(reset.state.phase, Idle)
  assert_eq(reset.state.values, 0)
}

///|
test "form ignores stale completion after reset" {
  let received : Ref[@minimoon.Emit[Result[Int32, Error]]?] = Ref(None)
  let submit = (_value : Int32, done : @minimoon.Emit[Result[Int32, Error]]) => {
    received.val = Some(done)
    @minimoon.none
  }
  let validate = (value : Int32) => Ok(value)
  let model : Model[Int32, Int32] = {
    initial: 1,
    state: {
      values: 1,
      field_errors: Map([]),
      phase: Idle,
      result: None,
      error: None,
    },
    active: None,
    last_values: None,
  }
  let emit = @minimoon.Emit(_ => @minimoon.none)
  let (pending, _) = update(model, Action(Submit), emit, validate, submit)
  let (reset, _) = update(pending, Action(Reset), emit, validate, submit)
  match received.val {
    Some(done) => {
      let _ = done(Ok(9))
      assert_eq(reset.state.phase, Idle)
      assert_eq(reset.state.values, 1)
    }
    None => fail("submit did not retain a completion callback")
  }
}
