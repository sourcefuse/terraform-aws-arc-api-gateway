usage_plan = {
  name        = "myapp-usage-plan"
  description = "Usage plan for MyApp API"

  quota_settings = {
    limit  = 10000    # Max requests
    offset = 0        # Start counting from 0
    period = "MONTH"  # DAY | WEEK | MONTH
  }

  throttle_settings = {
    burst_limit = 200  # Max concurrent requests
    rate_limit  = 100  # Requests per second
  }
}