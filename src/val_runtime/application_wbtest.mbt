///|
test "application disposal frees page bindings stores subscriptions and registry addresses" {
  for _cycle = 0; _cycle < 100; _cycle = _cycle + 1 {
    let owner = Application::new()
    let address = owner.address
    let shared = owner.build(fn() {
        owner.create_state_with_init(
          _ => (0, none),
          (model, msg : Int32, _) => (model + msg, none),
          Some((_, emit) => every("tick", 1000, emit.emit(1))),
        )
      }).0
    let page = owner.with_pages(Graph::new)
    let value = page.build(() => page.select_shared(shared, value => value + 0))
    page.attach_shared_runtime(fn() { () }, fn() { () })
    assert_eq(page.run(() => value.read()), 0)
    assert_eq(owner.page_count(), 1)
    assert_eq(page.shared_binding_order.length(), 1)
    assert_eq(page.state_store_count_for_test(), 1)
    assert_eq(owner.graph.state_store_count_for_test(), 1)
    assert_eq(owner.graph.subscription_provider_count_for_test(), 1)
    owner.dispose()
    assert_true(applications.get(address) is None)
    assert_eq(owner.page_count(), 0)
    assert_eq(page.shared_binding_order.length(), 0)
    assert_eq(page.state_store_count_for_test(), 0)
    assert_eq(owner.graph.state_store_count_for_test(), 0)
    assert_eq(owner.graph.subscription_provider_count_for_test(), 0)
    assert_true(page.disposed.val)
    owner.dispose()
  }
}

///|
test "command inbox keeps nested batches FIFO across partial drains and reentrant delivery" {
  let app = Application::new()
  let seen : Array[Int32] = []
  let cmd = fn(i) {
    CmdMessage(fn() {
      seen.push(i)
      CmdNone
    })
  }
  app.enqueue(CmdBatch([cmd(1), CmdBatch([cmd(2), cmd(3)])]))
  assert_true(app.next() is None)
  app.start()
  if app.next() is Some(CmdMessage(run)) {
    ignore(run())
  }
  app.enqueue(cmd(4))
  while app.next() is Some(CmdMessage(run)) {
    ignore(run())
  }
  assert_eq(seen, [1, 2, 3, 4])
  app.set_wake(fn() { if app.next() is Some(CmdMessage(run)) { ignore(run()) } })
  app.enqueue(cmd(5))
  assert_eq(seen, [1, 2, 3, 4, 5])
  app.dispose()
  app.enqueue(cmd(6))
  assert_eq(app.pending_count(), 0)
}

///|
test "a handler can enqueue and dispose while the wake callback is draining" {
  let app = Application::new()
  let seen : Array[Int32] = []
  let command = fn(value) {
    CmdMessage(fn() {
      seen.push(value)
      CmdNone
    })
  }
  app.enqueue(
    CmdMessage(fn() {
      seen.push(1)
      app.enqueue(command(3))
      CmdNone
    }),
  )
  app.enqueue(
    CmdMessage(fn() {
      seen.push(2)
      app.dispose()
      CmdNone
    }),
  )
  app.start()
  app.set_wake(fn() {
    while app.next() is Some(CmdMessage(run)) {
      ignore(run())
    }
  })
  app.enqueue(command(4))
  assert_eq(seen, [1, 2])
  assert_eq(app.pending_count(), 0)
  assert_true(app.next() is None)
}
