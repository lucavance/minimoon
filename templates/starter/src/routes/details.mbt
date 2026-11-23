///|
pub let details : @minimoon.RouteSpec[String] = @minimoon.route_spec(
  @minimoon.route("pages/details/details"),
  encode=source => [@minimoon.query("from", source)],
  decode=fields => {
    match fields.get("from") {
      Some(source) if source != "" => Ok(source)
      _ =>
        Err(
          @minimoon.decode_error("details requires a non-empty from parameter"),
        )
    }
  },
  preview=() => "Home",
)
