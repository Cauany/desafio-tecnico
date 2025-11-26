require "test_helper"

class EmailMessagesControllerTest < ActionDispatch::IntegrationTest
  test "should get associate_customer" do
    get email_messages_associate_customer_url
    assert_response :success
  end
end
