require "test_helper"

class ItemTest < ActiveSupport::TestCase
  def valid_item(attrs = {})
    Item.new({ kind: "lost", title: "青い傘", category: "傘", place: "図書館", occurred_on: Date.current }.merge(attrs))
  end

  test "valid with required fields" do
    assert valid_item.valid?
  end

  test "requires title, place and date" do
    assert_not valid_item(title: "").valid?
    assert_not valid_item(place: "").valid?
    assert_not valid_item(occurred_on: nil).valid?
  end

  test "kind and category must be from the lists" do
    assert_not valid_item(kind: "stolen").valid?
    assert_not valid_item(category: "宇宙船").valid?
  end

  test "photo must be an image" do
    item = valid_item
    item.photo.attach(io: file_fixture("note.txt").open, filename: "note.txt", content_type: "text/plain")
    assert_not item.valid?
    item.photo.attach(io: file_fixture("photo.png").open, filename: "photo.png", content_type: "image/png")
    assert item.valid?
  end

  test "search hides resolved items unless asked" do
    assert_not_includes Item.search({}), items(:old_wallet)
    assert_includes Item.search({ show_resolved: "1" }), items(:old_wallet)
  end

  test "search by keyword, kind and category" do
    assert_equal [ items(:key_found) ], Item.search({ q: "自転車" }).to_a
    assert Item.search({ kind: "found" }).all? { |i| i.kind == "found" }
    assert Item.search({ category: "傘" }).all? { |i| i.category == "傘" }
  end
end
