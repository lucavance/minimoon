///|
pub(all) enum EditorMode {
  Resume
  NewDraft
  Edit(Int32)
}

///|
pub(all) struct EditorInput {
  source : String
  mode : EditorMode
}

///|
pub let editor : @minimoon.RouteSpec[EditorInput] = @minimoon.route_spec(
  @minimoon.route("pages/draft_editor/draft_editor"),
  encode=input => {
    let fields = [@minimoon.query("from", input.source)]
    match input.mode {
      Resume => fields.push(@minimoon.query("mode", "resume"))
      NewDraft => fields.push(@minimoon.query("mode", "new"))
      Edit(id) => {
        fields.push(@minimoon.query("mode", "edit"))
        fields.push(@minimoon.query("id", id.to_string()))
      }
    }
    fields
  },
  decode=fields => {
    guard fields.get("from") is Some(source) && source != "" else {
      return Err(
        @minimoon.decode_error(
          "draft_editor requires a non-empty from parameter",
        ),
      )
    }
    let mode = match fields.get("mode").unwrap_or("resume") {
      "resume" => Resume
      "new" => NewDraft
      "edit" => {
        let id = @strconv.parse_int(fields.get("id").unwrap_or("")) catch {
          _ => 0
        }
        guard id > 0 else {
          return Err(
            @minimoon.decode_error("draft_editor requires a positive id"),
          )
        }
        Edit(id)
      }
      _ => return Err(@minimoon.decode_error("unknown editor mode"))
    }
    Ok({ source, mode, })
  },
  preview=() => { source: "preview", mode: Resume, },
)
