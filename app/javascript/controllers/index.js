// app/javascript/controllers/index.js
import { application } from "./application"

import DropdownController from "./dropdown_controller"
application.register("dropdown", DropdownController)

import SidebarController from "./sidebar_controller"
application.register("sidebar", SidebarController)

import ChartController from "./chart_controller"
application.register("chart", ChartController)

import PointsController from "./points_controller"
application.register("points", PointsController)

import TripsController from "./trips_controller"
application.register("trips", TripsController)

import RoutesController from "./routes_controller"
application.register("routes", RoutesController)

import TabsController from "./tabs_controller"
application.register("tabs", TabsController)