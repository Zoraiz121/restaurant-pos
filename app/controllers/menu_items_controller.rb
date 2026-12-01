class MenuItemsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_menu_category
  before_action :set_menu_item, only: [ :show, :edit, :update, :destroy ]

  def index
    authorize MenuItem
    @menu_items = policy_scope(MenuItem)
      .where(menu_category: @menu_category)
      .order(:name)
  end

  def show
    authorize @menu_item
  end

  def new
    @menu_item = @menu_category.menu_items.build
    authorize @menu_item
  end

  def create
    @menu_item = @menu_category.menu_items.build(menu_item_params)
    authorize @menu_item

    if @menu_item.save
      redirect_to menu_category_menu_items_path(@menu_category),
                  notice: "Menu item created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @menu_item
  end

  def update
    authorize @menu_item

    if @menu_item.update(menu_item_params)
      redirect_to menu_category_menu_items_path(@menu_category),
                  notice: "Menu item updated successfully.",
                  status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @menu_item

    if @menu_item.destroy
      redirect_to menu_category_menu_items_path(@menu_category),
                  notice: "Menu item deleted successfully.",
                  status: :see_other
    else
      redirect_to menu_category_menu_items_path(@menu_category),
                  alert: @menu_item.errors.full_messages.to_sentence,
                  status: :see_other
    end
  end

  private

  def set_menu_category
    @menu_category = policy_scope(MenuCategory).find(params[:menu_category_id])
  end

  def set_menu_item
    @menu_item = policy_scope(MenuItem)
      .where(menu_category: @menu_category)
      .find(params[:id])
  end

  def menu_item_params
    params.require(:menu_item).permit(
      :name,
      :description,
      :price,
      :availability_status
    )
  end
end
