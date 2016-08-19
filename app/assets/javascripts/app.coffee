# AngularJSの設定ファイル
# 依存ライブラリを記述する
app = angular.module('otomail', ['ui.bootstrap', 'ngResource', 'ngRoute', 'ngMessages', 'oitozero.ngSweetAlert'])

# CSRFのトークンを設定するようにする
app.config ($httpProvider) ->
  authToken = $("meta[name=\"csrf-token\"]").attr("content")
  $httpProvider.defaults.headers.common["X-CSRF-TOKEN"] = authToken

#app.config ($routeProvider, $locationProvider) ->
#  $locationProvider.html5Mode true
#  $routeProvider.when '/',                    redirectTo:  '/dashboard'
#  $routeProvider.when '/dashboard',           templateUrl: '/templates/dashboard.html', controller: 'DashboardCtrl'
#  $routeProvider.when '/admin/media_scaffold/:id/edit', templateUrl: '/admin/views/media_scaffold/edit.html', controller: 'MediaScaffoldController'

app.directive('emailUniqueValidator',
  ($http,$q) ->
    return {
    restrict: "A",
    require: "ngModel",
    link: (scope,element,attrs,ngModel) ->
      ngModel.$validators.unique = (modelValue,viewValue) ->
        element.bind('blur', (e) ->
          id = attrs.id || 0
          if !ngModel || !element.val()
            return
          value = modelValue || viewValue
#          console.log(value)
#          console.log(id)
          $http.post('/api/authors/valid_unique', {'author':{'id': id, email: element.val()}})
          .then(
            () ->
              #console.log('OK?')
              ngModel.$setValidity('unique', true);
            () ->
              #console.log('NG?')
              ngModel.$setValidity('unique', false);
          )
        )
    }
)

app.directive('pidUniqueValidator',
  ($http,$q) ->
    return {
    restrict: "A",
    require: "ngModel",
    link: (scope,element,attrs,ngModel) ->
      ngModel.$validators.unique = (modelValue,viewValue) ->
        element.bind('blur', (e) ->
          id = attrs.id || 0
          if !ngModel || !element.val()
            return
          value = modelValue || viewValue
          #          console.log(value)
          #          console.log(id)
          $http.post('/api/authors/valid_unique', {'author':{'id': id, private_id: element.val()}})
          .then(
            () ->
              #console.log('OK?')
              ngModel.$setValidity('unique', true);
            () ->
              #console.log('NG?')
              ngModel.$setValidity('unique', false);
          )
        )
    }
)
