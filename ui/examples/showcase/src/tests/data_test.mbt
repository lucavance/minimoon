///|
test "data showcase covers calendar range data table and pagination state" {
  let runtime = @testing.mount(@data.program())
  assert_true(runtime.query(@testing.by_id("data-calendar-range")) is Some(_))
  assert_true(runtime.query(@testing.by_id("data-table")) is Some(_))
  assert_true(runtime.query(@testing.by_id("data-pagination")) is Some(_))
  let before = runtime.get(@testing.by_id("data-calendar")).text_content()
  let _ = runtime.tap(@testing.by_event_key("data-calendar/next"))
  assert_true(
    runtime.get(@testing.by_id("data-calendar")).text_content() != before,
  )
  let _ = runtime.tap(@testing.by_event_key("data-pagination/next"))
  assert_eq(
    runtime.get(@testing.by_event_key("data-pagination/1")).prop("ariaSelected"),
    Some(Json::boolean(true)),
  )
  let table_before = runtime.get(@testing.by_id("data-table")).text_content()
  let _ = runtime.tap(@testing.by_event_key("data-table/sort/count"))
  assert_true(
    runtime.get(@testing.by_id("data-table")).text_content() != table_before,
  )
  let _ = runtime.dispose()
}
