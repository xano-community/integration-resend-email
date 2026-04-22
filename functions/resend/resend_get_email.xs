function "resend_get_email" {
  description = "Retrieve email delivery status by ID"
  input {
    text email_id { description = "Resend email ID to retrieve" }
  }
  stack {
    api.request {
      url = "https://api.resend.com/emails/" ~ $input.email_id
      method = "GET"
      headers = ["Authorization: Bearer " ~ $env.RESEND_API_KEY]
      mock = {
        "retrieves email successfully": { response: { status: 200, result: { id: "re_abc123def456", from: "you@example.com", to: ["user@example.com"], subject: "Hello", created_at: "2024-01-15T10:30:00.000Z", last_event: "delivered" } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Resend API error: " ~ $api_result.response.result
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "retrieves email successfully" {
    input = { email_id: "re_abc123def456" }
    expect.to_equal ($response.id) { value = "re_abc123def456" }
    expect.to_equal ($response.last_event) { value = "delivered" }
  }
}