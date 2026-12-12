class ItemsController < ApplicationController
  before_action :set_item, only: %i[ show edit update destroy ]

  def index
    @items = Item.search(params).with_attached_photo.order(occurred_on: :desc, created_at: :desc)
  end

  def show
  end

  def new
    @item = Item.new(kind: params[:kind].presence_in(Item::KINDS.keys) || "lost", occurred_on: Date.current)
  end

  def edit
  end

  def create
    @item = Item.new(item_params)
    if @item.save
      redirect_to @item, notice: "登録しました。"
    else
      render :new, status: 422
    end
  end

  def update
    if @item.update(item_params)
      redirect_to @item, notice: "更新しました。"
    else
      render :edit, status: 422
    end
  end

  def destroy
    @item.destroy!
    redirect_to items_path, notice: "削除しました。", status: :see_other
  end

  private

    def set_item
      @item = Item.find(params.expect(:id))
    end

    def item_params
      params.expect(item: [ :kind, :title, :category, :place, :occurred_on, :description, :photo ])
    end
end
