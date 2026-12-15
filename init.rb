Redmine::Plugin.register :entra_id do
  name "Entra ID"
  author "EEA"
  description "Enable login using Microsoft EntraID"
  version '1.0.0'
  url "https://github.com/eea/redmine_entra_id"
  author_url "https://github.com/eea/redmine_entra_id/graphs/contributors"

  settings default: {
    enabled: false,
    client_id: "",
    client_secret: "",
    tenant_id: ""
  }, partial: "settings/entra_id"
end

Rails.application.config.after_initialize do
  require_relative "lib/entra_id/password_authentication"

  EmailAddress.include EmailAddress::Identifiable
  User.include User::Identifiable
  User.singleton_class.prepend EntraId::PasswordAuthentication

  SettingsController.include EntraId::MaskableSettings
  UserQuery.include EntraId::UserQueryPatch
end
