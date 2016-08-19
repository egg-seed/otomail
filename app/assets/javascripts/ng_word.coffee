# Place all the behaviors and hooks related to the matching controller here.
# All this logic will automatically be available in application.js.
# You can use CoffeeScript in this file: http://coffeescript.org/

ng_app = angular.module('otomail')

ng_app.factory 'NgWord', ($resource, $http) ->
  class NgWord
    constructor: (errorHandler) ->
      @service = $resource('/api/ng_words/:id',
        { id: '@id' },
        { update: { method: 'PUT' }})
      @errorHandler = errorHandler
    all: ->
      @service.query((-> null), @errorHandler)

    create: (attrs) ->
      new @service(ng_word: attrs).$save ((ng_word) -> attrs.id = ng_word.id), @errorHandler
      attrs

    delete: (ng_word) ->
      new @service().$delete { id: ng_word.id }, (-> null), @errorHandler

    update: (ng_word, attrs) ->
      new @service(ng_word: attrs).$update {id: ng_word.id}, (-> null), @errorHandler


ng_app.controller "NgWordController", ($scope, NgWord) ->

# 初期データを用意するメソッド
  $scope.init = ->
    @ngWordService = new NgWord(serverErrorHandler)
    $scope.list = @ngWordService.all()
  # ng_wordを追加する
  $scope.addNgWord = (str, other_str) ->
    if confirm  str +  "を追加しますか?"
      str = $.trim(str)
      other_str = $.trim(other_str)
      ng_word = @ngWordService.create('str' : str, 'other_str':  other_str)
      # initメソッドで用意したlistの一番最初にng_wordを追加する
      if str && other_str
        $scope.list.unshift(ng_word)
        # 入力テキストフィールドを空にする
        $scope.str = ""
        $scope.other_str = ""

  $scope.updateNgWord = (ng_word) ->
    if confirm ng_word.str +  "を更新しますか?"
#     console.log(ng_word)
      @ngWordService.update(ng_word, 'str': ng_word.str, 'other_str':  ng_word.other_str)
  $scope.deleteNgWord = (ng_word) ->
    # console.log(ng_word)
    if confirm ng_word.str +  "を削除しますか?"
      @ngWordService.delete(ng_word)
      $scope.list.splice($scope.list.indexOf(ng_word), 1)

  serverErrorHandler = ->
    alert("サーバーでエラーが発生しました。画面を更新し、もう一度試してください。")
