///|
test "layout ABI creation and updates keep their decoder separate from route inputs" {
  let source = app_runtime_package_source(
    [Json::object({ "package": Json::string("src/pages/home") })],
    [Json::object({ "id": Json::string("home") })],
  )
  assert_true(source.contains("input_json : String, layout_json : String"))
  assert_true(source.contains("minimoon_decode_input(input_json)"))
  assert_true(
    source.contains("let layout = minimoon_decode_layout(layout_json)"),
  )
  assert_true(
    source.contains("@page0.program().create_runtime(input~, layout~)"),
  )
  assert_true(source.contains("@minimoon.PageLayout::from_json(value)"))
  assert_true(source.contains("minimoon_runtime_update_layout"))
  assert_true(
    source.contains(
      "instance.update_layout(minimoon_decode_layout(layout_json))",
    ),
  )
  assert_true(
    source.contains("#export_name(\"minimoon_runtime_update_layout\")"),
  )
  assert_false(source.contains("wx.getWindowInfo"))
  assert_false(source.contains("wx.getMenuButtonBoundingClientRect"))
}
