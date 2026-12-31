///|
test "feedback showcase retains message history and appends new messages" {
  let runtime = @testing.mount(@feedback.program())
  let initial = runtime.get(@testing.by_id("feedback-messages")).text_content()
  assert_true(initial.contains("Message 0"))
  let _ = runtime.tap(@testing.by_event_key("feedback/append"))
  assert_true(
    runtime
    .get(@testing.by_id("feedback-messages"))
    .text_content()
    .contains("New message 10"),
  )
  let _ = runtime.tap(@testing.by_event_key("feedback/prepend"))
  assert_true(
    runtime
    .get(@testing.by_id("feedback-messages"))
    .text_content()
    .contains("Older message -1"),
  )
  let _ = runtime.dispose()
}
