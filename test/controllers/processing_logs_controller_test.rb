require "test_helper"

class ProcessingLogsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get processing_logs_url
    assert_response :success
  end
end
