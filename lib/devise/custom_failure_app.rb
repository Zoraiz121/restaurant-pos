module Devise
  class CustomFailureApp < FailureApp
    def redirect
      super
      self.status = 303
    end
  end
end
