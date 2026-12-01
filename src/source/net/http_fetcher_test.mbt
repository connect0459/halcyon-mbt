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
