///|
fn retained_update_bench(b : @bench.T, nodes : Int32) -> Unit {
  let runtime = page(
      id="bench",
      route=route("pages/bench/bench"),
      title="Bench",
      build=_ => {
        let (value, emit) = create_pure_state(false, update=(v, _ : Unit) => !v)
        let stable = div(
          Array::makei(nodes - 2, i => text("row-" + i.to_string())),
        )
        value.view(v => {
          fragment([
            button(
              on_tap=emit(()),
              event_key="toggle",
              if v {
                "B"
              } else {
                "A"
              },
            ),
            stable,
          ])
        })
      },
    )
    .create_runtime()
    .unwrap()
  defer ignore(runtime.dispose())
  ignore(runtime.lifecycle("onLoad", "{}"))
  ignore(runtime.mount())
  b.bench(fn() { b.keep(runtime.dispatch("toggle", "{}")) })
  println("MINIMOON_RETAINED " + nodes.to_string() + " " + b.dump_summaries())
}

///|
test "retained branch 100" (b : @bench.T) {
  retained_update_bench(b, 100)
}

///|
test "retained branch 500" (b : @bench.T) {
  retained_update_bench(b, 500)
}

///|
test "retained branch 2000" (b : @bench.T) {
  retained_update_bench(b, 2000)
}
