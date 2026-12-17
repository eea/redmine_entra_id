module EntraId
  module ApplicationControllerExclusive
    extend ActiveSupport::Concern

    included do
      before_action :reject_local_api_access_when_exclusive
    end

    private

    def reject_local_api_access_when_exclusive
      return unless EntraId.exclusive?
      return unless api_request?
      user = ::User.current
      return if user.anonymous?
      return if user.authenticated_via_entra?

      render_error :message => l(:entra_id_local_api_access_disabled), :status => 403
    end
  end
end
