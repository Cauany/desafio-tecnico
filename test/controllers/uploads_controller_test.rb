require "test_helper"

class UploadsControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get new_upload_url
    assert_response :success
  end
end
