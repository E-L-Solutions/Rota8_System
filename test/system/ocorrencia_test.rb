require "application_system_test_case"

class OcorrenciaTest < ApplicationSystemTestCase
  setup do
    @ocorrencium = ocorrencia(:one)
  end

  test "visiting the index" do
    visit ocorrencia_url
    assert_selector "h1", text: "Ocorrencia"
  end

  test "should create ocorrencium" do
    visit ocorrencia_url
    click_on "New ocorrencium"

    fill_in "Caminho anexo", with: @ocorrencium.caminho_anexo
    fill_in "Data", with: @ocorrencium.data
    fill_in "Descricao", with: @ocorrencium.descricao
    fill_in "Ponto", with: @ocorrencium.ponto_id
    fill_in "Usuario", with: @ocorrencium.usuario_id
    click_on "Create Ocorrencium"

    assert_text "Ocorrencium was successfully created"
    click_on "Back"
  end

  test "should update Ocorrencium" do
    visit ocorrencium_url(@ocorrencium)
    click_on "Edit this ocorrencium", match: :first

    fill_in "Caminho anexo", with: @ocorrencium.caminho_anexo
    fill_in "Data", with: @ocorrencium.data
    fill_in "Descricao", with: @ocorrencium.descricao
    fill_in "Ponto", with: @ocorrencium.ponto_id
    fill_in "Usuario", with: @ocorrencium.usuario_id
    click_on "Update Ocorrencium"

    assert_text "Ocorrencium was successfully updated"
    click_on "Back"
  end

  test "should destroy Ocorrencium" do
    visit ocorrencium_url(@ocorrencium)
    accept_confirm { click_on "Destroy this ocorrencium", match: :first }

    assert_text "Ocorrencium was successfully destroyed"
  end
end
