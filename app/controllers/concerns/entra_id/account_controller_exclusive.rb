module EntraId
  module AccountControllerExclusive
    extend ActiveSupport::Concern

    included do
      before_action :reject_local_login_when_exclusive, only: [ :login ]
    end

    private

    def reject_local_login_when_exclusive
      return unless request.post?
      return unless EntraId.exclusive?

      flash[:error] = l(:entra_id_local_login_disabled)
      redirect_to signin_path
    end
  end
end
