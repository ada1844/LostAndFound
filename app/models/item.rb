class Item < ApplicationRecord
  KINDS = { "lost" => "探しています", "found" => "拾いました" }.freeze
  CATEGORIES = %w[財布・カード 鍵 スマホ・電子機器 文房具 衣類・帽子 傘 水筒・弁当箱 教科書・ノート その他].freeze
  PHOTO_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze

  has_one_attached :photo

  validates :kind, inclusion: { in: KINDS.keys }
  validates :title, presence: true, length: { maximum: 50 }
  validates :category, inclusion: { in: CATEGORIES }
  validates :place, presence: true, length: { maximum: 50 }
  validates :occurred_on, presence: true
  validates :description, length: { maximum: 500 }
  validate :photo_must_be_image

  scope :unresolved, -> { where(resolved: false) }

  def self.search(params)
    items = all
    items = items.unresolved unless params[:show_resolved] == "1"
    items = items.where(kind: params[:kind]) if KINDS.key?(params[:kind])
    items = items.where(category: params[:category]) if CATEGORIES.include?(params[:category])
    if params[:q].present?
      q = "%#{sanitize_sql_like(params[:q])}%"
      items = items.where("title LIKE :q OR description LIKE :q OR place LIKE :q", q: q)
    end
    items
  end

  def kind_label = KINDS[kind]
  def lost? = kind == "lost"

  private

    def photo_must_be_image
      return unless photo.attached?

      errors.add(:photo, "は JPEG・PNG・GIF・WebP の画像にしてください") unless photo.content_type.in?(PHOTO_TYPES)
      errors.add(:photo, "は 5MB 以下にしてください") if photo.blob.byte_size > 5.megabytes
    end
end
