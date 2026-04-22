function "resend_send_email" {
  description = "Send a transactional email with HTML or text body"
  input {
    text from { description = "Sender email address (e.g. you@yourdomain.com)" }
    text to { description = "Recipient email address or comma-separated list" }
    text subject { description = "Email subject line" }
    text html? { description = "HTML body content" }
    text text? { description = "Plain text body content" }
    text reply_to? { description = "Reply-to email address" }
    text cc? { description = "CC email address or comma-separated list" }
    text bcc? { description = "BCC email address or comma-separated list" }
    json tags? { description = "Array of tag objects [{name: 'category', value: 'welcome'}]" }
    text scheduled_at? { description = "ISO 8601 datetime to schedule delivery" }
  }
  stack {
    var $params {
      value = {
        from: $input.from,
        to: $input.to,
        subject: $input.subject
      }
    }
    var.update $params { value = $params|set_ifnotnull:"html":$input.html }
    var.update $params { value = $params|set_ifnotnull:"text":$input.text }
    var.update $params { value = $params|set_ifnotnull:"reply_to":$input.reply_to }
    var.update $params { value = $params|set_ifnotnull:"cc":$input.cc }
    var.update $params { value = $params|set_ifnotnull:"bcc":$input.bcc }
    var.update $params { value = $params|set_ifnotnull:"tags":$input.tags }
    var.update $params { value = $params|set_ifnotnull:"scheduled_at":$input.scheduled_at }

    api.request {
      url = "https://api.resend.com/emails"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.RESEND_API_KEY, "Content-Type: application/json"]
      params = $params
      mock = {
        "sends email successfully": { response: { status: 200, result: { id: "re_abc123def456" } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Resend API error: " ~ $api_result.response.result
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "sends email successfully" {
    input = { from: "you@example.com", to: "user@example.com", subject: "Hello", html: "<p>Hi there</p>" }
    expect.to_equal ($response.id) { value = "re_abc123def456" }
  }
}