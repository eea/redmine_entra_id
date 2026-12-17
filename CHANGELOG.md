# Changelog

## 1.1.1

- Fixed: API guard resolved the `User` constant to the plugin's `EntraId::User`
  sync value object, which made every authenticated API request raise 500; use `::User.current`

## 1.1.0

- Exclusive mode is now controlled by the `ENTRA_ID_EXCLUSIVE` environment
  variable (`true`, `1`, `yes` or `on`); the plugin setting no longer has an effect
- Local account sign-in is rejected while exclusive mode is enabled (flash error,
  redirect back to the login page)
- Removed the `bypass=true` local login exception
- API access (API key, HTTP Basic, OAuth token) is rejected with 403 for local
  accounts while exclusive mode is enabled; Entra ID synced accounts keep API access
- The plugin settings page shows the local account login state read-only instead of the exclusive checkbox

## 1.0.0

- Redmine 6.1 compliance
- `sync:users` no longer reactivates users already `locked` in Redmine
- `sync:users` locks users with `@discomap.eea.europa.eu` email addresses on create and update
- show Entra ID OID on user edit and group edit pages
- show `EEA Entra ID synced at` on user edit and group edit pages
- group edit form now mirrors the user edit layout with `Information` and `Authentication` sections
- tests updated for the new user sync status policy
- EEA Entra ID sync policy integrated into `README.md`

## 0.0.1

- initial Entra ID OAuth login support
- automatic user creation and identity linking
- Entra ID user sync with OID and sync timestamp storage
- Entra ID group sync and membership reconciliation
- plugin configuration UI, exclusive mode, and admin sync visibility
- test suite, Graph client integration, and project documentation
