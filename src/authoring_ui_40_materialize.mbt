///|
fn encoded_path_segment(value : String) -> String {
  let output = StringBuilder(capacity=value.length())
  for character in value.iter() {
    if (character >= 'a' && character <= 'z') ||
      (character >= 'A' && character <= 'Z') ||
      (character >= '0' && character <= '9') ||
      character == '_' ||
      character == '-' {
      output.write_char(character)
    } else {
      output.write_char('_')
      output.write_string(character.to_int().to_string(radix=16))
      output.write_char('_')
    }
  }
  output.to_string()
}

///|
fn index_bindings(
  bindings : Array[NodeBinding],
  output : Map[String, @renderer.PageEvent[Cmd]],
  bound : Set[Int32],
) -> Unit {
  for binding in bindings {
    match binding {
      DirectBinding(event) => {
        guard !output.contains(event.key()) else {
          abort("duplicate event binding marker: " + event.key())
        }
        output[event.key()] = event
      }
      NestedBindings(id, children) => {
        bound.add(id)
        index_bindings(children, output, bound)
      }
    }
  }
}

///|
fn materialized_event_key(
  binding : @renderer.PageEvent[Cmd],
  path : String,
) -> String {
  let parts = binding.key().split("|").collect()
  if parts.length() > 1 && parts[1] != "" {
    parts[1].to_owned()
  } else {
    "v/" + path + "/" + binding.kind().host_name()
  }
}

///|
priv struct CachedMaterialization {
  raw : @ui.Node
  tree : @ui.Node
  first : Int32
  end : Int32
}

///|
priv struct Materialization {
  nodes : Map[(Int32, String), CachedMaterialization]
  // The log contains marker strings only. No page handler survives disposal.
  registrations : Array[(String, String)]
}

///|
fn Materialization::new() -> Materialization {
  { nodes: Map([]), registrations: [], }
}

///|
priv struct Projection {
  previous : Materialization
  next : Materialization
  bindings : Map[String, @renderer.PageEvent[Cmd]]
  bound : Set[Int32]
  events : @renderer.Events[GraphMessage]
}

///|
fn Projection::register(
  self : Projection,
  key : String,
  marker : String,
) -> Unit {
  let binding = self.bindings[marker]
  self.next.registrations.push((key, marker))
  ignore(
    self.events.custom(key, binding.kind(), payload => {
      match binding.decode(payload) {
        Ok(command) => Ok(GraphCommand(command))
        Err(error) => Err(error)
      }
    }),
  )
}

///|
fn materialize_node(
  node : @ui.Node,
  path : String,
  projection : Projection,
) -> @ui.Node {
  match node {
    @ui.Text(_) | @ui.Empty => node
    @ui.Retained(identity, child) => {
      if !projection.bound.contains(identity) {
        return node
      }
      let cache_key = (identity, path)
      let first = projection.next.registrations.length()
      let tree = if projection.previous.nodes.get(cache_key) is Some(hit) &&
        physical_equal(node, hit.raw) {
        for index in hit.first..<hit.end {
          let (key, marker) = projection.previous.registrations[index]
          projection.register(key, marker)
        }
        hit.tree
      } else {
        @ui.retained(identity, materialize_node(child, path, projection))
      }
      projection.next.nodes[cache_key] = {
        raw: node,
        tree,
        first,
        end: projection.next.registrations.length(),
      }
      tree
    }
    @ui.Fragment(children) => {
      let output : Array[@ui.Node] = []
      for index = 0; index < children.length(); index = index + 1 {
        output.push(
          materialize_node(
            children[index],
            path + "/i:" + index.to_string(),
            projection,
          ),
        )
      }
      @ui.fragment(output)
    }
    @ui.KeyedFragment(children) => {
      let output : Array[@ui.KeyedNode] = []
      for child in children {
        output.push(
          @ui.keyed(
            child.key(),
            materialize_node(
              child.node(),
              path + "/k:" + encoded_path_segment(child.key()),
              projection,
            ),
          ),
        )
      }
      @ui.keyed_fragment(output)
    }
    @ui.Element(tag, attrs, children) => {
      let next_attrs = attrs.map(attr => {
        if attr.name.has_prefix("on_") && attr.value.has_prefix("$minimoon:") {
          let binding = projection.bindings
            .get(attr.value)
            .unwrap_or_else(fn() {
              abort("missing event binding: " + attr.value)
            })
          let key = materialized_event_key(binding, path)
          projection.register(key, attr.value)
          @ui.attr(attr.name, key)
        } else {
          attr
        }
      })
      let next_children : Array[@ui.Node] = []
      for index = 0; index < children.length(); index = index + 1 {
        next_children.push(
          materialize_node(
            children[index],
            path + "/i:" + index.to_string(),
            projection,
          ),
        )
      }
      @ui.element(tag, attrs=next_attrs, children=next_children)
    }
  }
}

///|
fn materialize(
  node : Node,
  events : @renderer.Events[GraphMessage],
  previous : Materialization,
  next : Materialization,
) -> @ui.Node {
  if node.bindings.is_empty() {
    return node.raw
  }
  let bindings : Map[String, @renderer.PageEvent[Cmd]] = Map([])
  let bound : Set[Int32] = Set([node.id])
  index_bindings(node.bindings, bindings, bound)
  materialize_node(node.raw, "root", {
    previous,
    next,
    bindings,
    bound,
    events,
  })
}
