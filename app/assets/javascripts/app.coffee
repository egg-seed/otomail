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

app.directive('authorEmailUniqueValidator',
  ($http,$q) ->
    return {
    restrict: "A",
    require: "ngModel",
    link: (scope,element,attrs,ngModel) ->

      ngModel.$validators.unique = (modelValue,viewValue) ->
        value = modelValue || viewValue
        if value == undefined
          return $http.get('').then(
            () ->
              return
            () ->
              return
          )
        valid = true

        def = $q.defer();

#        try
#          $http.post('/api/authors/valid_unique', {'author':{'email': value}})
##        .catch(
##          (e)->
##            console.log("got an error in initial processing",e)
##            valid = false
##            false
##        )
#          .then(
#            () ->
#              console.log('OK?')
#              #            console.log($q.reject())
#
#              true
#            () ->
#              console.log('error?')
#              $q.reject('exists')
#          ).promise
#        catch e
#          console.log("got an error in initial processing",e)
#          false


#        def.promise
#        console.log('-----------------')
#        console.log(valid)
#        true
        # return false
#        console.log(status.status)
#        status.status
#        console.log(scope.flag)
        # return status
#        if status
#          return true
#        return false
#        console.log(a)
#        return false
    }

)

