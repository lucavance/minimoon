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
test "submit validates edits and retry reuses the last submitted value once normalized" {
  let submitted : Array[Int32] = []
  let callbacks : Array[@minimoon.Emit[Result[Int32, Error]]] = []
  let submit = (value, done) => {
    submitted.push(value)
    callbacks.push(done)
    @minimoon.none
  }
  let validate = (value : Int32) => {
    if value > 0 {
      Ok(value * 10)
    } else {
      Err({ "value": "invalid" })
    }
  }
  let mut model : Model[Int32, Int32] = {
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
  let messages : Array[Message[Int32, Int32]] = []
  let emit = @minimoon.Emit(message => {
    messages.push(message)
    @minimoon.none
  })
  let send = message => {
    let (next, _) = update(model, message, emit, validate, submit)
    model = next
  }
  let complete = (index, result) => {
    ignore(callbacks[index](result))
    send(messages.pop().unwrap())
  }
  send(Action(Retry))
  assert_true(submitted.is_empty())
  send(Action(Submit))
  send(Action(Submit))
  send(Action(Retry))
  send(Action(SetValues(7)))
  assert_eq(model.state.values, 10)
  assert_eq(submitted, [10])
  complete(0, Err(Failure::Failure("offline")))
  assert_eq(model.state.phase, Failed)
  assert_true(model.state.error is Some(_))
  send(Action(SetValues(2)))
  send(Action(Retry))
  assert_eq(submitted, [10, 10])
  assert_true(model.state.error is None)
  complete(0, Ok(99))
  assert_eq(model.state.phase, Submitting)
  complete(1, Ok(20))
  assert_eq(model.state.result, Some(20))
  send(Action(SetValues(0)))
  send(Action(Submit))
  assert_eq(model.state.field_errors.get("value"), Some("invalid"))
  assert_eq(submitted, [10, 10])
  send(Action(SetValues(3)))
  send(Action(Submit))
  assert_eq(submitted, [10, 10, 30])
  send(Action(Cancel))
  complete(2, Ok(42))
  assert_eq(model.state.phase, Cancelled)
  assert_eq(model.state.result, None)
  send(Action(Retry))
  assert_eq(submitted, [10, 10, 30, 30])
  send(Action(Reset))
  complete(3, Err(Failure::Failure("late")))
  assert_eq(model.state.phase, Idle)
  assert_eq(model.state.values, 1)
  assert_true(model.state.error is None)
  send(Action(Retry))
  assert_eq(submitted.length(), 4)
}
