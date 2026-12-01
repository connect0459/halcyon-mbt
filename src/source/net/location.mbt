///|
fn origin_end(url : String) -> Int32 {
  match url.find("://") {
    Some(i) =>
      match url[i + 3:].find("/") {
        Some(j) => i + 3 + j
        None => url.length()
      }
    None => url.length()
  }
}

///|
fn resolve_location(base : String, location : String) -> String {
  if location.contains("://") {
    location
  } else if location.has_prefix("//") {
    let scheme_end = base.find(":").unwrap_or(0)
    base[:scheme_end + 1].to_owned() + location
  } else if location.has_prefix("/") {
    base[:origin_end(base)].to_owned() + location
  } else {
    let start = origin_end(base)
    let without_suffix = match base[start:].find_by(c => c == '?' || c == '#') {
      Some(i) => base[:start + i].to_owned()
      None => base
    }
    match without_suffix[start:].rev_find("/") {
      Some(i) => without_suffix[:start + i + 1].to_owned() + location
      None => without_suffix + "/" + location
    }
  }
}
