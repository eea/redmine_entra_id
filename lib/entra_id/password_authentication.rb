module EntraId::PasswordAuthentication
  def try_to_login!(*args)
    return nil if EntraId.exclusive?

    super
  end
end
