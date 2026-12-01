///|
pub struct HttpFetcher {}

///|
pub fn HttpFetcher::new() -> HttpFetcher {
  HttpFetcher::{ }
}

///|
pub impl @source.Fetcher for HttpFetcher with fn fetch(_, url) {
  let (response, body) = @http.get(url) catch {
    e => raise @source.FetchError::Failed(e.to_string())
  }
  if response.code >= 200 && response.code < 300 {
    body.binary()
  } else if response.code == 404 {
    raise @source.FetchError::NotFound(url)
  } else {
    raise @source.FetchError::Failed("HTTP \{response.code} \{response.reason}")
  }
}
