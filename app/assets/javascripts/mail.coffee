# Place all the behaviors and hooks related to the matching controller here.
# All this logic will automatically be available in application.js.
# You can use CoffeeScript in this file: http://coffeescript.org/
ng_app = angular.module('otomail')

ng_app.factory 'Author', ($resource, $http) ->
  class Author
    constructor: (errorHandler) ->
      @service = $resource('/api/authors/:id',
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
      new @service(author: attrs).$save ((author) -> attrs.id = author.id), @errorHandler
      attrs

    delete: (author) ->
      new @service().$delete { id: author.id }, (-> null), @errorHandler

    update: (author, attrs) ->
      new @service(author: attrs).$update {id: author.id}, (-> null), @errorHandler


ng_app.controller "AuthorController", ($scope, Author) ->
  $scope.emailEnableValue = true

# 初期データを用意するメソッド
  $scope.init = ->
    @authorService = new Author(serverErrorHandler)
    $scope.sortType     = 'id'
    $scope.sortReverse  = false
    $scope.searchName   = ''

    $scope.list = @authorService.all()

  $scope.find = (id) ->
    @authorService = new Author(serverErrorHandler)
    $scope.mail = @authorService.find(id)


  $scope.isEnable = (medium, index) ->
    block = 'block'
#    if index == 3
#      block = 'block'
    if medium.enable
      return block + ' label-success'
    else
      return block + ' label-default'

  $scope.toggleSpoofedEmail = (author) ->
    $scope.emailEnableValue = author.email_enable
    console.log(author)

  # authorを追加する
  $scope.addAuthor = (str, other_str) ->
    str = $.trim(str)
    other_str = $.trim(other_str)
    author = @authorService.create('str' : str, 'other_str':  other_str)
    # initメソッドで用意したlistの一番最初にauthorを追加する
    if str && other_str
      $scope.list.unshift(author)
      # 入力テキストフィールドを空にする
      $scope.str = ""
      $scope.other_str = ""

  $scope.updateAuthor = (author) ->
#    console.log(author)
    @authorService.update(author, 'str': author.str, 'other_str':  author.other_str)
  $scope.deleteAuthor = (author) ->
    console.log(author)
    if confirm author.name +  "を削除しますか?"
      @authorService.delete(author)
      $scope.list.splice($scope.list.indexOf(author), 1)

  serverErrorHandler = ->
    alert("サーバーでエラーが発生しました。画面を更新し、もう一度試してください。")
