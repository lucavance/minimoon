///|
test "Starter upgrade preserves custom fields and app version and rejects conflicting pins" {
  let changes = []
  let text = "name = \"acme/work\"\nversion = \"5.1.0\"\nimport {\n  \"lampclaw/minimoon@0.3.2\", # core\n}\n"
  let result = upgrade_module(text, changes)
  assert_true(result.contains("version = \"5.1.0\""))
  assert_true(result.contains("@0.4.0\", # core"))
  assert_eq(upgrade_module(result, changes), result)
  let starter = starter_package_json()
    .replace(old="5.7.8", new="5.7.6")
    .replace(
      old="\"private\": true",
      new="\"private\": true, \"scripts\": {\"mine\": \"keep\"}",
    )
  let updated = upgrade_package(starter, changes)
  assert_true(updated.contains("\"mine\": \"keep\""))
  assert_eq(upgrade_package(updated, changes), updated)
  let conflict = try {
    ignore(upgrade_package(starter.replace(old="5.7.6", new="custom"), []))
    false
  } catch {
    _ => true
  }
  assert_true(conflict)
}
