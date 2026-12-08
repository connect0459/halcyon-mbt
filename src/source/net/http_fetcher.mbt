///|
/// A fetcher that reads a location over HTTP with a GET, following redirects.
pub struct HttpFetcher {
  priv max_redirects : Int32
}

///|
/// A fetcher that follows at most `max_redirects` redirects (5 by default).
pub fn HttpFetcher::new(max_redirects~ : Int32 = 5) -> HttpFetcher {
  HttpFetcher::{ max_redirects, }
}

///|
fn is_redirect(code : Int32) -> Bool {
  code == 301 || code == 302 || code == 303 || code == 307 || code == 308
}

///|
/// The body of a successful response.
///
/// A 404 raises `NotFound`, holding the location that was asked for even when a
/// redirect led elsewhere. A redirect without a `Location` header, one past
/// `max_redirects`, any other status and any transport error raise `Failed`.
pub impl @source.Fetcher for HttpFetcher with fn fetch(self, url) {
  let mut current = url
  let mut redirects = 0
  while true {
    let (response, body) = @http.get(current) catch {
      e => raise @source.FetchError::Failed(e.to_string())
    }
    let code = response.code.to_int()
    if code >= 200 && code < 300 {
      return body.binary()
    } else if is_redirect(code) {
      guard response.headers.get("Location") is Some(location) else {
        raise @source.FetchError::Failed(
          "HTTP \{response.code} \{response.reason} without a Location header",
        )
      }
      if redirects >= self.max_redirects {
        raise @source.FetchError::Failed("too many redirects")
      }
      redirects += 1
      current = resolve_location(current, location)
    } else if code == 404 {
      raise @source.FetchError::NotFound(url)
    } else {
      raise @source.FetchError::Failed(
        "HTTP \{response.code} \{response.reason}",
      )
    }
  }
  panic()
}
