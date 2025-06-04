// Configure your import map in config/importmap.rb

// import "@hotwired/turbo-rails"
import "./controllers"
// app/javascript/application.js
import "@fontsource/inter"

import { Turbo } from "@hotwired/turbo-rails"
Turbo.session.drive = false
import "leaflet"
