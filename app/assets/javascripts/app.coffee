# AngularJSの設定ファイル
# 依存ライブラリを記述する
app = angular.module('otomail', ['ui.bootstrap', 'ngResource', 'ngRoute', 'oitozero.ngSweetAlert'])

# CSRFのトークンを設定するようにする
app.config ($httpProvider) ->
  authToken = $("meta[name=\"csrf-token\"]").attr("content")
  $httpProvider.defaults.headers.common["X-CSRF-TOKEN"] = authToken

#app.config ($routeProvider, $locationProvider) ->
#  $locationProvider.html5Mode true
#  $routeProvider.when '/',                    redirectTo:  '/dashboard'
#  $routeProvider.when '/dashboard',           templateUrl: '/templates/dashboard.html', controller: 'DashboardCtrl'
#  $routeProvider.when '/admin/media_scaffold/:id/edit', templateUrl: '/admin/views/media_scaffold/edit.html', controller: 'MediaScaffoldController'