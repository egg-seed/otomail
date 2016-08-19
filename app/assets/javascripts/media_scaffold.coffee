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

    find: (id, successHandler) ->
      @service.get(id: id, ((list)->
          successHandler?(list)
          list),
        @errorHandler)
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
  #
  $scope.find = (id) ->
    @mediaScaffoldService = new MediaScaffold(serverErrorHandler)
    $scope.media_scaffold = @mediaScaffoldService.find(id)


  # media_scaffoldを追加する
  $scope.addMediaScaffold = (media_scaffold) ->
    if confirm media_scaffold.name +  "を追加しますか?"
      media_scaffold = @mediaScaffoldService.create(
        'name':            media_scaffold.name,
        'icon':            media_scaffold.icon,
        'time_span':       media_scaffold.time_span,
        'max_characters':  media_scaffold.max_characters,
        'email':           media_scaffold.email,
        'enable':          media_scaffold.enable
      )

      if !media_scaffold.enable
        media_scaffold.enable = false

      # console.log(media_scaffold)

      # initメソッドで用意したlistの一番最初にmedia_scaffoldを追加する
      if media_scaffold
        $scope.list.unshift(media_scaffold)
        # 入力テキストフィールドを空にする
        $scope.media_scaffold.name = ""
        $scope.media_scaffold.icon = ""
        $scope.media_scaffold.email = ""
        # フォームの初期値 が設定されているものはそのまま残す
        $scope.media_scaffold.time_span = 0
        $scope.media_scaffold.max_characters = 9999
        $scope.media_scaffold.enable = true

  $scope.updateMediaScaffold = (media_scaffold) ->
    if confirm media_scaffold.name +  "を更新しますか?"
      @mediaScaffoldService.update(
        media_scaffold,
        'name':            media_scaffold.name,
        'icon':            media_scaffold.icon,
        'time_span':       media_scaffold.time_span,
        'max_characters':  media_scaffold.max_characters,
        'email':           media_scaffold.email,
        'enable':          media_scaffold.enable
      )
      .then (
        ( value ) ->
           # alert('success')
           window.location.href = '/admin/media_scaffold/index';
      )
      .catch( (data, status) ->
         # alert('error')
    )

  # 投稿先の有効 無効を切り替える
  $scope.toggleMediaScaffold = (media_scaffold) ->
    @mediaScaffoldService.update(media_scaffold, enable: media_scaffold.enable)

  $scope.deleteMediaScaffold = (media_scaffold) ->
    # console.log(media_scaffold)
    if confirm media_scaffold.name +  "を削除しますか?"
      @mediaScaffoldService.delete(media_scaffold)
      $scope.list.splice($scope.list.indexOf(media_scaffold), 1)

  serverErrorHandler = ->
    alert("サーバーでエラーが発生しました。画面を更新し、もう一度試してください。")
