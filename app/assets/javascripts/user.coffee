# Place all the behaviors and hooks related to the matching controller here.
# All this logic will automatically be available in application.js.
# You can use CoffeeScript in this file: http://coffeescript.org/
ng_app = angular.module('otomail')

ng_app.factory 'User', ($resource, $http) ->
  class User
    constructor: (errorHandler) ->
      @service = $resource('/api/users/:id',
        { id: '@id' },
        { update: { method: 'PUT' }})
      @errorHandler = errorHandler
    all: ->
      @service.query((-> null), @errorHandler)

    create: (attrs) ->
      new @service(user: attrs).$save ((user) -> attrs.id = user.id), @errorHandler
      attrs

    delete: (user) ->
      new @service().$delete { id: user.id }, (-> null), @errorHandler

    update: (user, attrs) ->
      new @service(user: attrs).$update {id: user.id}, (-> null), @errorHandler

ng_app.controller "UserController", ($scope, User) ->

# 初期データを用意するメソッド
  $scope.init = ->
    @userService = new User(serverErrorHandler)
    $scope.list = @userService.all()
    $scope.roles = [{'role': 'admin', 'name':'管理者'}, {'role': 'write', 'name':'更新'}, {'role': 'read', 'name':'閲覧'}]
  # userを追加する
  # :name, :email, :role, :password
  $scope.addUser = (user) ->
    # 名前が重複していないかをチェック
    for i, cur_user of $scope.list
      if $.trim(user.name) == cur_user.name
        alert("その名前は既に使用されています")
        return

    if confirm  user.name +  "を追加しますか?"
      user = @userService.create('name' : $.trim(user.name), 'email': $.trim(user.email), 'role': user.role, password: user.password)
      # initメソッドで用意したlistの一番最初にuserを追加する
      if user.name && user.email && user.password && user.role
        $scope.list.unshift(user)
        # $scope.list[0].password = ""
        # 入力テキストフィールドを空にする
        $scope.user = ""

  $scope.updateUser = (user) ->
    # 名前が重複していないかをチェック
    for i, cur_user of $scope.list
      if cur_user.id != user.id && $.trim(user.name) == cur_user.name
        alert("その名前は既に使用されています")
        return

    if confirm user.name +  "を更新しますか?"
#     console.log(user)
      @userService.update(user, 'name' : $.trim(user.name), 'email': $.trim(user.email), 'role': user.role, password: user.password)
  $scope.deleteUser = (user) ->
# console.log(user)
    if confirm user.name +  "を削除しますか?"
      @userService.delete(user)
      $scope.list.splice($scope.list.indexOf(user), 1)

  serverErrorHandler = ->
    alert("サーバーでエラーが発生しました。画面を更新し、もう一度試してください。")


