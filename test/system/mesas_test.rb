require "application_system_test_case"

class MesasTest < ApplicationSystemTestCase
  setup do
    @mesa = mesas(:one)
  end

  test "visiting the index" do
    visit mesas_url
    assert_selector "h1", text: "Mesas"
  end

  test "should create mesa" do
    visit mesas_url
    click_on "New mesa"

    fill_in "Estado", with: @mesa.estado
    fill_in "Identificacao", with: @mesa.identificacao
    fill_in "Ponto", with: @mesa.ponto_id
    click_on "Create Mesa"

    assert_text "Mesa was successfully created"
    click_on "Back"
  end

  test "should update Mesa" do
    visit mesa_url(@mesa)
    click_on "Edit this mesa", match: :first

    fill_in "Estado", with: @mesa.estado
    fill_in "Identificacao", with: @mesa.identificacao
    fill_in "Ponto", with: @mesa.ponto_id
    click_on "Update Mesa"

    assert_text "Mesa was successfully updated"
    click_on "Back"
  end

  test "should destroy Mesa" do
    visit mesa_url(@mesa)
    accept_confirm { click_on "Destroy this mesa", match: :first }

    assert_text "Mesa was successfully destroyed"
  end
end
