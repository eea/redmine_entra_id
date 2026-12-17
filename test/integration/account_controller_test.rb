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
    with_modified_env("ENTRA_ID_EXCLUSIVE" => nil) do
      with_settings plugin_entra_id: { enabled: true }, login_required: false do
        get signin_path

        assert_response :success
        assert_select "#entra-id-form", count: 1
        assert_select "button", text: "Log in with EEA Microsoft Entra ID", count: 1
        assert_select "#login-form", count: 1
        assert_select "input#username", count: 1
        assert_select "input#password", count: 1
      end
    end
  end

  test "exclusive via env var only entra id button appears" do
    with_modified_env("ENTRA_ID_EXCLUSIVE" => "true") do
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
  end

  test "exclusive via env var bypass param does not show login form" do
    with_modified_env("ENTRA_ID_EXCLUSIVE" => "true") do
      with_settings plugin_entra_id: { enabled: true }, login_required: false do
        get signin_path, params: { bypass: "true" }

        assert_response :success
        assert_select "#login-form", count: 0
        assert_select "input#username", count: 0
        assert_select "input#password", count: 0
      end
    end
  end

  test "exclusive via env var local login post is rejected" do
    with_modified_env("ENTRA_ID_EXCLUSIVE" => "true") do
      with_settings plugin_entra_id: { enabled: true }, login_required: false do
        post signin_path, params: { username: "admin", password: "monkey" }

        assert_response :redirect
        assert_redirected_to signin_path
      end
    end
  end

  test "non exclusive local login post is not rejected by the plugin" do
    with_modified_env("ENTRA_ID_EXCLUSIVE" => nil) do
      with_settings plugin_entra_id: { enabled: true }, login_required: false do
        post signin_path, params: { username: "definitely-not-a-user", password: "wrong" }

        assert_response :success
      end
    end
  end

  test "exclusive via env var api access as local account is rejected" do
    with_modified_env("ENTRA_ID_EXCLUSIVE" => "true") do
      with_settings plugin_entra_id: { enabled: true }, login_required: false do
        key = User.find(1).api_key

        get "/issues.json", :headers => { "X-Redmine-API-Key" => key }

        assert_response :forbidden
      end
    end
  end

  test "exclusive via env var api access as entra synced account is allowed" do
    with_modified_env("ENTRA_ID_EXCLUSIVE" => "true") do
      with_settings plugin_entra_id: { enabled: true }, login_required: false do
        user = User.find(1)
        user.update_columns(:oid => "test-entra-oid")
        key = user.api_key

        get "/issues.json", :headers => { "X-Redmine-API-Key" => key }

        assert_response :success
      end
    end
  end

  test "non exclusive api access as local account is allowed" do
    with_modified_env("ENTRA_ID_EXCLUSIVE" => nil) do
      with_settings plugin_entra_id: { enabled: true }, login_required: false do
        key = User.find(1).api_key

        get "/issues.json", :headers => { "X-Redmine-API-Key" => key }

        assert_response :success
      end
    end
  end
end
