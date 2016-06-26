# Place all the behaviors and hooks related to the matching controller here.
# All this logic will automatically be available in application.js.
# You can use CoffeeScript in this file: http://coffeescript.org/
ng_app = angular.module('otomail')

ng_app.factory 'MediaScaffold', ($resource, $http) ->
  class MediaScaffold
    constructor: (errorHandler) ->
      @service = $resource('/api/media_scaffolds/:id',
        { id: '@id' },
        { update: { method: 'PUT' }})
      @errorHandler = errorHandler
    all: ->
      @service.query((-> null), @errorHandler)

    create: (attrs) ->
      new @service(media_scaffold: attrs).$save ((media_scaffold) -> attrs.id = media_scaffold.id), @errorHandler
      attrs

    delete: (media_scaffold) ->
      new @service().$delete { id: media_scaffold.id }, (-> null), @errorHandler

    update: (media_scaffold, attrs) ->
      new @service(media_scaffold: attrs).$update {id: media_scaffold.id}, (-> null), @errorHandler


ng_app.controller "MediaScaffoldController", ($scope, MediaScaffold) ->

# 初期データを用意するメソッド
  $scope.init = ->
    @mediaScaffoldService = new MediaScaffold(serverErrorHandler)
    $scope.list = @mediaScaffoldService.all()
  # media_scaffoldを追加する
  $scope.addMediaScaffold = (str, other_str) ->
    str = $.trim(str)
    other_str = $.trim(other_str)
    media_scaffold = @mediaScaffoldService.create('str' : str, 'other_str':  other_str)
    # initメソッドで用意したlistの一番最初にmedia_scaffoldを追加する
    if str && other_str
      $scope.list.unshift(media_scaffold)
      # 入力テキストフィールドを空にする
      $scope.str = ""
      $scope.other_str = ""

  $scope.updateMediaScaffold = (media_scaffold) ->
#    console.log(media_scaffold)
    @mediaScaffoldService.update(media_scaffold, 'str': media_scaffold.str, 'other_str':  media_scaffold.other_str)
  $scope.deleteMediaScaffold = (media_scaffold) ->
    console.log(media_scaffold)
    if confirm media_scaffold.name +  "を削除しますか?"
      @mediaScaffoldService.delete(media_scaffold)
      $scope.list.splice($scope.list.indexOf(media_scaffold), 1)

  serverErrorHandler = ->
    alert("サーバーでエラーが発生しました。画面を更新し、もう一度試してください。")
