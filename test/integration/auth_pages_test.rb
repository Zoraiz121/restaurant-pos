require "test_helper"

class AuthPagesTest < ActionDispatch::IntegrationTest
  test "sign in page renders cleanly" do
    get new_user_session_path

    assert_response :success
    assert_select "form[action=?]", user_session_path
    assert_select "input[name=?]", "user[email]"
    assert_select "input[name=?]", "user[password]"
    assert_select "a[href=?]", new_restaurant_registration_path
  end

  test "forgot password page renders cleanly" do
    get new_user_password_path

    assert_response :success
    assert_select "form[action=?]", user_password_path
    assert_select "input[name=?]", "user[email]"
  end

  test "restaurant registration page renders cleanly" do
    get new_restaurant_registration_path

    assert_response :success
    assert_select "form[action=?]", restaurant_registration_path
    assert_select "input[name=?]", "restaurant[name]"
    assert_select "input[name=?]", "user[email]"
    assert_select "input[name=?]", "user[password]"
    assert_select "a[href=?]", new_user_session_path
  end
end
