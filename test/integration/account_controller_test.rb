# frozen_string_literal: true

require_relative "../test_helper"

class AccountControllerTest < Redmine::IntegrationTest
  test "plugin disabled no entra id button appears" do
    with_settings plugin_entra_id: { enabled: false }, login_required: false do
      get signin_path

      assert_response :success
      assert_select "#entra-id-form", count: 0
      assert_select "button", text: "Log in with EEA Microsoft Entra ID", count: 0
      assert_select "#login-form", count: 1
      assert_select "input#username", count: 1
      assert_select "input#password", count: 1
    end
  end

  test "plugin enabled entra id button and regular form appear" do
    with_settings plugin_entra_id: { enabled: true, exclusive: false }, login_required: false do
      get signin_path

      assert_response :success
      assert_select "#entra-id-form", count: 1
      assert_select "button", text: "Log in with EEA Microsoft Entra ID", count: 1
      assert_select "#login-form", count: 1
      assert_select "input#username", count: 1
      assert_select "input#password", count: 1
    end
  end

  test "plugin enabled and exclusive only entra id button appears" do
    ENV["ENTRA_ID_EXCLUSIVE"] = "true"
    with_settings plugin_entra_id: { enabled: true }, login_required: false do
      get signin_path

      assert_response :success
      assert_select "#entra-id-form", count: 1
      assert_select "button", text: "Log in with EEA Microsoft Entra ID", count: 1
      assert_select "#login-form", count: 0
      assert_select "input#username", count: 0
      assert_select "input#password", count: 0
    end
  end

  test "bypass parameter does not expose local login in exclusive mode" do
    ENV["ENTRA_ID_EXCLUSIVE"] = "true"
    with_settings plugin_entra_id: { enabled: true }, login_required: false do
      get signin_path, params: { bypass: "true" }

      assert_response :success
      assert_select "#entra-id-form", count: 1
      assert_select "button", text: "Log in with EEA Microsoft Entra ID", count: 1
      assert_select "#login-form", count: 0
      assert_select "input#username", count: 0
      assert_select "input#password", count: 0
    end
  end

  test "exclusive mode rejects direct password login" do
    ENV["ENTRA_ID_EXCLUSIVE"] = "true"
    with_settings plugin_entra_id: { enabled: true }, login_required: false do
      post signin_path, params: { username: "admin", password: "admin" }

      assert_nil session[:user_id]
    end
  end

  test "exclusive mode blocks password authentication but leaves API keys alone" do
    ENV["ENTRA_ID_EXCLUSIVE"] = "true"
    user = User.find_by_login("admin")

    assert_nil User.try_to_login("admin", "admin")
    assert_equal user, User.find_by_api_key(user.api_key)
  end
end
