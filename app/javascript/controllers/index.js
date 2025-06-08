import { Application } from "@hotwired/stimulus"
import { definitionsFromContext } from "@hotwired/stimulus-webpack-helpers"

// Iniciar Stimulus
const application = Application.start()

// Carregar automaticamente todos os controllers de app/javascript/controllers
const context = require.context(".", true, /\.js$/)
application.load(definitionsFromContext(context))
