///|
/// Run the shipped CommonJS page and observe its actual setData calls.
pub fn replay_source() -> String {
  validation_application_boot() +
  (
    #|const fs = require("node:fs"), path = require("node:path")
    #|const [dist, file] = process.argv.slice(1)
    #|const report = {schemaVersion: 1, host: "simulated-setData", ok: false, page: "", steps: [], checks: [], writes: 0, bytes: 0}
    #|let host, step, index = -1, stepStart = 0, definition, unloadedAt
    #|const calls = new Map(), writes = [], errors = [], storage = new Map()
    #|const flush = () => new Promise(resolve => setImmediate(resolve))
    #|const requireEqual = (expected, actual, label) => {
    #|  if (JSON.stringify(expected) !== JSON.stringify(actual)) {
    #|    const error = new Error(label)
    #|    error.expected = expected
    #|    error.actual = actual
    #|    throw error
    #|  }
    #|}
    #|function findControl(event) {
    #|  function visit(node, field) {
    #|    if (!node || typeof node !== "object") return
    #|    if (Object.values(node.events || {}).includes(event)) return {node, field}
    #|    for (const [i, child] of (node.children || []).entries()) {
    #|      const found = visit(child, field + ".children[" + i + "]")
    #|      if (found) return found
    #|    }
    #|  }
    #|  for (const [key, value] of Object.entries(host.data)) {
    #|    const hit = visit(value?.tree, key + ".tree")
    #|    if (hit) return hit
    #|  }
    #|  // Native reference fixtures may expose a bound control directly.
    #|  if (typeof host.replayControl === "function") return host.replayControl(event)
    #|}
    #|function setData(patch, callback) {
    #|  const fields = Object.keys(patch), bytes = Buffer.byteLength(JSON.stringify(patch), "utf8")
    #|  writes.push({fields, bytes})
    #|  report.writes++
    #|  report.bytes += bytes
    #|  for (const [key, value] of Object.entries(patch)) {
    #|    const parts = key.replace(/\[(\d+)\]/g, ".$1").split(".")
    #|    let owner = this.data
    #|    for (const part of parts.slice(0,-1)) owner = owner[part]
    #|    owner[parts.at(-1)] = structuredClone(value)
    #|  }
    #|  if (callback) callback()
    #|}
    #|function pending(method, options) {
    #|  if (!calls.has(method)) calls.set(method, [])
    #|  const entry = {options, aborted: false, done: false}
    #|  calls.get(method).push(entry)
    #|  return {abort() { entry.aborted = true; options.fail?.({errMsg: method + ":fail abort"}) }}
    #|}
    #|function complete(s) {
    #|  const entry = calls.get(s.method)?.[s.index ?? 0]
    #|  requireEqual(true, Boolean(entry && !entry.done), "pending wx." + s.method)
    #|  if (!["success","fail"].includes(s.outcome)) throw new Error("expected success or fail")
    #|  entry.done = true
    #|  if (s.method === "setStorage" && s.outcome === "success") storage.set(entry.options.key, structuredClone(entry.options.data))
    #|  entry.options[s.outcome]?.(s.result || {})
    #|}
    #|// Advance the app's timers only when the scenario requests it.
    #|let virtualTime = 0, timerId = 0
    #|const timers = new Map()
    #|function schedule(fn, ms, repeat, args) {
    #|  const id = ++timerId, delay = Math.max(1, Number(ms) || 0)
    #|  timers.set(id,{fn, due:virtualTime + delay, period:repeat ? delay : 0, args})
    #|  return id
    #|}
    #|globalThis.setTimeout = (fn,ms,...args) => schedule(fn,ms,false,args)
    #|globalThis.setInterval = (fn,ms,...args) => schedule(fn,ms,true,args)
    #|globalThis.clearTimeout = globalThis.clearInterval = id => timers.delete(id)
    #|Date.now = () => 1700000000000 + virtualTime
    #|async function advance(ms) {
    #|  if (!Number.isSafeInteger(ms) || ms < 0) throw new Error("invalid clock advance")
    #|  const end = virtualTime + ms
    #|  for (;;) {
    #|    const next = [...timers].filter(([,t]) => t.due <= end).sort((a,b) => a[1].due-b[1].due || a[0]-b[0])[0]
    #|    if (!next) break
    #|    const [id,timer] = next
    #|    virtualTime = timer.due
    #|    if (timer.period) timer.due += timer.period
    #|    else timers.delete(id)
    #|    timer.fn(...timer.args)
    #|    await flush()
    #|  }
    #|  virtualTime = end
    #|}
    #|const previous = new Map()
    #|function dispatch(s) {
    #|  if (!["tap","input","change","focus","blur","confirm"].includes(s.kind)) throw new Error("unsupported event kind")
    #|  const control = findControl(s.key)
    #|  requireEqual(true, Boolean(control), "registered event " + s.key)
    #|  previous.set(s.key, {field:control.field, identity:control.node.identity, scalar:control.scalar, index:writes.length})
    #|  const kind = s.kind[0].toUpperCase() + s.kind.slice(1)
    #|  host["__mmDispatch" + kind]({currentTarget:{dataset:{["minimoon" + kind]:s.key}}, target:{dataset:{}}, detail:s.detail || {}})
    #|}
    #|function check(s) {
    #|  let actual
    #|  switch (s.check) {
    #|    case "text": actual = JSON.stringify(host.data).includes(s.text); break
    #|    case "controlValue": actual = findControl(s.key)?.node.props.value ?? null; break
    #|    case "inputWrites": {
    #|      const before = previous.get(s.key), after = findControl(s.key)
    #|      requireEqual(true, Boolean(before && after), "bound input " + s.key)
    #|      requireEqual(before.identity, after.node.identity, "native input identity")
    #|      requireEqual(before.field, after.field, "native input path")
    #|      const prefix = before.field
    #|      actual = writes.slice(before.index).flatMap(w => w.fields).filter(k => k === prefix || k.startsWith(prefix + ".") || prefix.startsWith(k + ".") || prefix.startsWith(k + "[")).map(k => before.scalar && k === prefix ? "props.value" : k.startsWith(prefix + ".") ? k.slice(prefix.length + 1) : k)
    #|      break
    #|    }
    #|    case "calls": actual = calls.get(s.method)?.length || 0; break
    #|    case "aborted": actual = calls.get(s.method)?.[s.index ?? 0]?.aborted ?? null; break
    #|    case "writesAfterUnload": {
    #|      if (unloadedAt === undefined) throw new Error("page has not unloaded")
    #|      actual = writes.length - unloadedAt
    #|      break
    #|    }
    #|    case "keys": {
    #|      if (typeof host.replayKeys === "function") { actual = host.replayKeys(s.key); break }
    #|      const control = findControl(s.key)
    #|      requireEqual(true, Boolean(control), "keyed control")
    #|      const parent = control.field.replace(/\.children\[\d+\]$/, "")
    #|      const group = parent.replace(/\[(\d+)\]/g, ".$1").split(".").reduce((v,k) => v[k], host.data)
    #|      actual = group.children.map(child => child.identity)
    #|      break
    #|    }
    #|    default: throw new Error("unknown assertion " + s.check)
    #|  }
    #|  report.checks.push({index, check:s.check, expected:s.expected, actual})
    #|  requireEqual(s.expected, actual, s.check)
    #|}
    #|;(async () => {
    #|  try {
    #|    const scenario = JSON.parse(fs.readFileSync(file,"utf8"))
    #|    requireEqual(1,scenario.schemaVersion,"scenario schema")
    #|    if (!Array.isArray(scenario.steps) || !scenario.steps.length) throw new Error("expected scenario steps")
    #|    report.page = scenario.page
    #|    const routes = JSON.parse(fs.readFileSync(path.join(dist,"app.json"),"utf8")).pages
    #|    requireEqual(true, routes.includes(scenario.page), "registered page route")
    #|    for (const [key,value] of Object.entries(scenario.storage || {})) storage.set(key,value)
    #|    const controlled = new Set(scenario.controlled || ["request","setStorage"])
    #|    globalThis.wx = {
    #|      getStorage(o) { if (controlled.has("getStorage")) return pending("getStorage",o); if (storage.has(o.key)) o.success({data:structuredClone(storage.get(o.key))}); else o.fail({errMsg:"getStorage:fail data not found"}) },
    #|      setStorage(o) { if (controlled.has("setStorage")) return pending("setStorage",o); storage.set(o.key,structuredClone(o.data)); o.success({}) },
    #|      request(o) { return pending("request",o) }
    #|    }
    #|    globalThis.Page = page => { definition = page }
    #|    if (!fs.existsSync(path.join(dist, "app.js"))) throw new Error("build the app before replay")
    #|    const pageFile = path.join(dist, scenario.page + ".js")
    #|    bootApplication(pageFile)
    #|    require(pageFile)
    #|    if (!definition) throw new Error("page did not register")
    #|    host = {...definition, data:structuredClone(definition.data), setData}
    #|    console.error = (...items) => errors.push(items.map(String).join(" "))
    #|    for ([index, step] of scenario.steps.entries()) {
    #|      stepStart = writes.length
    #|      switch (step.op) {
    #|        case "load": host.onLoad(step.input || {}); host.onShow?.(); host.onReady?.(); break
    #|        case "advance": await advance(step.ms); break
    #|        case "event": dispatch(step); break
    #|        case "lifecycle":
    #|          if (!["onHide","onShow","onUnload","onPullDownRefresh","onReachBottom"].includes(step.hook)) throw new Error("unsupported page lifecycle")
    #|          host[step.hook]()
    #|          if (step.hook === "onUnload") unloadedAt = writes.length
    #|          break
    #|        case "complete": complete(step); break
    #|        case "assert": check(step); break
    #|        default: throw new Error("unknown scenario operation")
    #|      }
    #|      await flush()
    #|      if (errors.length) throw new Error(errors.join("\n"))
    #|      const detail = {index, op:step.op, writes:writes.slice(stepStart)}
    #|      if (step.op === "assert") detail.assertion = report.checks.at(-1)
    #|      report.steps.push(detail)
    #|    }
    #|    if (unloadedAt === undefined) host.onUnload?.()
    #|    disposeApplications()
    #|    await flush()
    #|    if (errors.length) throw new Error(errors.join("\n"))
    #|    report.ok = true
    #|  } catch (error) {
    #|    report.failure = {index,page:report.page,op:step?.op || "setup",message:error.message,expected:error.expected ?? null,actual:error.actual ?? null}
    #|    if (step && report.steps.at(-1)?.index !== index) report.steps.push({index, op:step.op, writes:writes.slice(stepStart), failure:report.failure})
    #|  }
    #|  process.stdout.write(JSON.stringify(report) + "\n", () => process.exit(report.ok ? 0 : 1))
    #|})()
  )
}
