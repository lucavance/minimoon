///|
test "Starter upgrade preserves custom fields and app version and rejects conflicting pins" {
  let changes = []
  let text = "name = \"acme/work\"\nversion = \"5.1.0\"\nimport {\n  \"lampclaw/minimoon@0.3.2\", # core\n}\n"
  let result = upgrade_module(text, changes)
  assert_true(result.contains("version = \"5.1.0\""))
  assert_true(result.contains("@0.4.2\", # core"))
  assert_eq(upgrade_module(result, changes), result)
  let starter = starter_package_json()
    .replace(old=@versions.weapp_tailwindcss_version, new="5.7.6")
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

///|
fn previous_starter_package(weapp : String) -> String raise {
  let manifest = @json.parse(starter_package_json())
  guard manifest
    is {
      "overrides": Object(overrides),
      "devDependencies": Object(dependencies),
      "devEngines": { "packageManager": Object(manager), .. },
      ..
    } else {
    fail("missing Starter tooling settings")
  }
  dependencies["weapp-tailwindcss"] = Json::string(weapp)
  manager["version"] = Json::string("1.4.5")
  overrides.remove("domutils")
  overrides.remove("postcss-selector-parser")
  manifest.stringify(indent=2)
}

///|
test "previous source Starter gains both security pins and respects custom overrides" {
  let previous = previous_starter_package("5.8.0")
  let changes = []
  let upgraded = upgrade_package(previous, changes)
  assert_eq(@json.parse(upgraded), @json.parse(starter_package_json()))
  assert_eq(changes.length(), 4)
  let repeated = []
  assert_eq(upgrade_package(upgraded, repeated), upgraded)
  assert_true(repeated.is_empty())
  for key in ["domutils", "postcss-selector-parser"] {
    let custom = previous.replace(
      old="\"overrides\": {",
      new="\"overrides\": {\"\{key}\": \"custom\",",
    )
    let error = try {
      ignore(upgrade_package(custom, []))
      ""
    } catch {
      err => err.to_string()
    }
    assert_true(error.contains("conflict at overrides." + key), msg=error)
  }
}

///|
test "upgrade published 0.4.0 pins and retire only the Starter picomatch override" {
  let current = starter_package_json()
  let published = previous_starter_package("5.7.8")
    .replace(old=">=26.15.1", new=">=26.13.1")
    .replace_all(old="8.5.35", new="8.5.33")
    .replace(old="1.3.0", new="1.2.2")
    .replace(
      old="\"overrides\": {",
      new="\"overrides\": {\"picomatch\": \"npm:@ryotsu/picomatch@4.0.7-a\",",
    )
  let changes = []
  let upgraded = upgrade_package(published, changes)
  assert_eq(@json.parse(upgraded), @json.parse(current))
  assert_eq(changes.length(), 9)
  let repeated = []
  assert_eq(upgrade_package(upgraded, repeated), upgraded)
  assert_true(repeated.is_empty())
  let custom = published.replace(
    old="npm:@ryotsu/picomatch@4.0.7-a",
    new="custom",
  )
  let kept = upgrade_package(custom, [])
  assert_true(kept.contains("\"picomatch\": \"custom\""))
  assert_eq(upgrade_package(kept, []), kept)
}
