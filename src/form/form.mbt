///|
priv enum Message[Values, Output] {
  Action(FormAction[Values])
  Completed(Ref[Unit], Result[Output, Error])
}

///|
fn[Values, Output] start(
  model : Model[Values, Output],
  values : Values,
  emit : @minimoon.Emit[Message[Values, Output]],
  submit : Submitter[Values, Output],
) -> (Model[Values, Output], @minimoon.Cmd) {
  let token = Ref(())
  let next = {
    ..model,
    state: {
      values,
      field_errors: Map([]),
      phase: Submitting,
      result: None,
      error: None,
    },
    active: Some(token),
    last_values: Some(values),
  }
  let done = emit.map((result : Result[Output, Error]) => {
    Completed(token, result)
  })
  (next, submit(values, done))
}

///|
fn[Values, Output] update(
  model : Model[Values, Output],
  message : Message[Values, Output],
  emit : @minimoon.Emit[Message[Values, Output]],
  validate : Validator[Values],
  submit : Submitter[Values, Output],
) -> (Model[Values, Output], @minimoon.Cmd) {
  match message {
    Action(SetValues(values)) => {
      if model.state.phase == Submitting {
        return @minimoon.no_cmd(model)
      }
      @minimoon.no_cmd({
        ..model,
        state: {
          values,
          field_errors: Map([]),
          phase: Idle,
          result: None,
          error: None,
        },
      })
    }
    Action(Retry) => {
      guard model.state.phase != Submitting && model.last_values is Some(values) else {
        return @minimoon.no_cmd(model)
      }
      start(model, values, emit, submit)
    }
    Action(Submit) => {
      if model.state.phase == Submitting {
        return @minimoon.no_cmd(model)
      }
      let values = model.state.values
      match validate(values) {
        Ok(values) => start(model, values, emit, submit)
        Err(field_errors) =>
          @minimoon.no_cmd({
            ..model,
            state: {
              values,
              field_errors,
              phase: Failed,
              result: None,
              error: None,
            },
          })
      }
    }
    Action(Cancel) => {
      if model.state.phase != Submitting {
        return @minimoon.no_cmd(model)
      }
      @minimoon.no_cmd({
        ..model,
        active: None,
        state: {
          values: model.state.values,
          field_errors: model.state.field_errors,
          phase: Cancelled,
          result: None,
          error: None,
        },
      })
    }
    Action(Reset) =>
      @minimoon.no_cmd({
        ..model,
        active: None,
        last_values: None,
        state: {
          values: model.initial,
          field_errors: Map([]),
          phase: Idle,
          result: None,
          error: None,
        },
      })
    Completed(token, result) => {
      guard model.active is Some(active) && physical_equal(active, token) else {
        return @minimoon.no_cmd(model)
      }
      match result {
        Ok(output) =>
          @minimoon.no_cmd({
            ..model,
            active: None,
            state: {
              values: model.state.values,
              field_errors: model.state.field_errors,
              phase: Succeeded,
              result: Some(output),
              error: None,
            },
          })
        Err(error) =>
          @minimoon.no_cmd({
            ..model,
            active: None,
            state: {
              values: model.state.values,
              field_errors: model.state.field_errors,
              phase: Failed,
              result: None,
              error: Some(error),
            },
          })
      }
    }
  }
}

///|
pub fn[Values : Eq, Output : Eq] create_form(
  initial : Values,
  validate : Validator[Values],
  submit : Submitter[Values, Output],
) -> (
  @minimoon.Val[FormState[Values, Output]],
  @minimoon.Emit[FormAction[Values]],
) {
  let (model, emit) = @minimoon.create_state(
    {
      initial,
      state: {
        values: initial,
        field_errors: Map([]),
        phase: Idle,
        result: None,
        error: None,
      },
      active: None,
      last_values: None,
    },
    update=(model, message, emit) => {
      update(model, message, emit, validate, submit)
    },
  )
  (model.map(model => model.state), emit.map(message => Action(message)))
}
