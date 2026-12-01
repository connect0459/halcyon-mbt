///|
async fn with_server(body : async (String) -> Unit) -> Unit {
  @async.with_task_group(async fn(group) {
    let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    let port = server.addr.port()
    group.spawn_bg(no_wait=true, async fn() {
      defer server.close()
      server.run_forever(async fn(request, _body, conn) {
        match request.path {
          "/image" => {
            conn.send_response(200, "OK", extra_headers={
              "Content-Length": "3",
            })
            conn.write(b"abc")
            conn.end_response()
          }
          "/moved" => {
            conn.send_response(301, "Moved Permanently", extra_headers={
              "Location": "/image",
              "Content-Length": "0",
            })
            conn.end_response()
          }
          "/moved-twice" => {
            conn.send_response(302, "Found", extra_headers={
              "Location": "/moved",
              "Content-Length": "0",
            })
            conn.end_response()
          }
          "/loop" => {
            conn.send_response(302, "Found", extra_headers={
              "Location": "/loop",
              "Content-Length": "0",
            })
            conn.end_response()
          }
          "/no-location" => {
            conn.send_response(302, "Found", extra_headers={
              "Content-Length": "0",
            })
            conn.end_response()
          }
          "/missing" => {
            conn.send_response(404, "Not Found", extra_headers={
              "Content-Length": "0",
            })
            conn.end_response()
          }
          _ => {
            conn.send_response(500, "Internal Server Error", extra_headers={
              "Content-Length": "0",
            })
            conn.end_response()
          }
        }
      })
    })
    body("http://127.0.0.1:\{port}")
  })
}

///|
async test "a successful response body is returned as bytes" {
  with_server(async fn(base) {
    let fetcher = @net.HttpFetcher::new()
    assert_eq(@source.Fetcher::fetch(fetcher, base + "/image"), b"abc")
  })
}

///|
async test "a 404 response is reported as not found" {
  with_server(async fn(base) {
    let fetcher = @net.HttpFetcher::new()
    try @source.Fetcher::fetch(fetcher, base + "/missing") catch {
      @source.FetchError::NotFound(url) => assert_eq(url, base + "/missing")
      e => fail("unexpected error: \{repr(e)}")
    } noraise {
      _ => fail("a 404 should not be fetched")
    }
  })
}

///|
async test "any other failing status is reported as a failure" {
  with_server(async fn(base) {
    let fetcher = @net.HttpFetcher::new()
    try @source.Fetcher::fetch(fetcher, base + "/boom") catch {
      @source.FetchError::Failed(reason) =>
        assert_eq(reason, "HTTP 500 Internal Server Error")
      e => fail("unexpected error: \{repr(e)}")
    } noraise {
      _ => fail("a 500 should not be fetched")
    }
  })
}

///|
async test "an unreachable server is reported as a failure" {
  let fetcher = @net.HttpFetcher::new()
  try @source.Fetcher::fetch(fetcher, "http://127.0.0.1:1/image") catch {
    @source.FetchError::Failed(_) => ()
    e => fail("unexpected error: \{repr(e)}")
  } noraise {
    _ => fail("an unreachable server should not be fetched")
  }
}

///|
async test "a redirect is followed to the final body" {
  with_server(async fn(base) {
    let fetcher = @net.HttpFetcher::new()
    assert_eq(@source.Fetcher::fetch(fetcher, base + "/moved"), b"abc")
  })
}

///|
async test "consecutive redirects are followed" {
  with_server(async fn(base) {
    let fetcher = @net.HttpFetcher::new()
    assert_eq(@source.Fetcher::fetch(fetcher, base + "/moved-twice"), b"abc")
  })
}

///|
async test "a redirect chain longer than the limit is reported as a failure" {
  with_server(async fn(base) {
    let fetcher = @net.HttpFetcher::new(max_redirects=2)
    try @source.Fetcher::fetch(fetcher, base + "/loop") catch {
      @source.FetchError::Failed(reason) =>
        assert_eq(reason, "too many redirects")
      e => fail("unexpected error: \{repr(e)}")
    } noraise {
      _ => fail("a redirect loop should not be fetched")
    }
  })
}

///|
async test "a redirect without a location is reported as a failure" {
  with_server(async fn(base) {
    let fetcher = @net.HttpFetcher::new()
    try @source.Fetcher::fetch(fetcher, base + "/no-location") catch {
      @source.FetchError::Failed(reason) =>
        assert_eq(reason, "HTTP 302 Found without a Location header")
      e => fail("unexpected error: \{repr(e)}")
    } noraise {
      _ => fail("a redirect without a location should not be fetched")
    }
  })
}

///|
async test "redirects are not followed when the limit is zero" {
  with_server(async fn(base) {
    let fetcher = @net.HttpFetcher::new(max_redirects=0)
    try @source.Fetcher::fetch(fetcher, base + "/moved") catch {
      @source.FetchError::Failed(reason) =>
        assert_eq(reason, "too many redirects")
      e => fail("unexpected error: \{repr(e)}")
    } noraise {
      _ => fail("a redirect should not be followed")
    }
  })
}
