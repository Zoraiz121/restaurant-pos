class MenuCategoriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_menu_category, only: [ :show, :edit, :update, :destroy ]

  def index
    authorize MenuCategory
    @menu_categories = policy_scope(MenuCategory).order(:name)
  end

  def show
    authorize @menu_category
  end

  def new
    @menu_category = current_user.restaurant.menu_categories.build
    authorize @menu_category
  end

  def create
    @menu_category = current_user.restaurant.menu_categories.build(menu_category_params)
    authorize @menu_category

    if @menu_category.save
      redirect_to menu_categories_path, notice: "Menu category created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @menu_category
  end

  def update
    authorize @menu_category

    if @menu_category.update(menu_category_params)
      redirect_to menu_categories_path, notice: "Menu category updated successfully.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @menu_category

    if @menu_category.destroy
      redirect_to menu_categories_path,
                  notice: "Menu category deleted successfully.",
                  status: :see_other
    else
      redirect_to menu_categories_path,
                  alert: @menu_category.errors.full_messages.to_sentence,
                  status: :see_other
    end
  end

  private

  def set_menu_category
    @menu_category = policy_scope(MenuCategory).find(params[:id])
  end

  def menu_category_params
    params.require(:menu_category).permit(:name, :description)
  end
end
