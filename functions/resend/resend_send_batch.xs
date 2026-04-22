function "resend_send_batch" {
  description = "Send up to 100 emails in a single batch request"
  input {
    json emails { description = "Array of email objects (max 100). Each needs: from, to, subject, and html or text" }
  }
  stack {
    api.request {
      url = "https://api.resend.com/emails/batch"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.RESEND_API_KEY, "Content-Type: application/json"]
      params = $input.emails
      mock = {
        "sends batch successfully": { response: { status: 200, result: { data: [{ id: "re_batch001" }, { id: "re_batch002" }] } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Resend API error: " ~ $api_result.response.result
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "sends batch successfully" {
    input = { emails: [{ from: "you@example.com", to: "a@example.com", subject: "Hi", html: "<p>A</p>" }, { from: "you@example.com", to: "b@example.com", subject: "Hi", html: "<p>B</p>" }] }
    expect.to_not_be_null ($response.data)
  }
}