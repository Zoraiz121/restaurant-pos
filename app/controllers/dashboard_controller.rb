class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @restaurant = current_user.restaurant
  end
end
