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
    default_media: ->
      $resource('/api/media_scaffolds/default_media', {}, {
        names: { method: 'GET', isArray: true }
      }).query((-> null), @errorHandler)

    create: (attrs) ->
      new @service(author: attrs).$save ((author) -> attrs.id = author.id), @errorHandler
      # attrs

    delete: (author) ->
      new @service().$delete { id: author.id }, (-> null), @errorHandler

    update: (author, attrs) ->
      new @service(author: attrs).$update {id: author.id}, (-> null), @errorHandler



ng_app.controller "AuthorController", ($scope, Author) ->
  $scope.emailEnableValue = true
  $scope.privateId = (author) ->
#    console.log(author)
#    console.log('---------')
    # AからZまでを格納
#    str = ''
    private_id = author.private_id
    str = ("0000000000000000000000000000000"+private_id).slice(-32)
#    console.log(str)
    return str
#    pidCharAt = private_id.split(/([0-9]+)/)
#    for  char in pidCharAt
#      if isFinite(char)
#        str += ("0000000000000000000000000000000"+char).slice(-32)
#      else
#        str += char
#    console.log(str)
#    return str



#    for i in [65..90]
#      str = str.replace(new RegExp(String.fromCharCode(i), 'g'), i*10)
#      # console.log(str)
#    # aからzまでを格納
#    for j in [97..122]
#      str = str.replace(new RegExp(String.fromCharCode(j), 'g'), j*10);
#    #console.log(str)
#    return parseFloat(str)

# 初期データを用意するメソッド
  $scope.init = ->
    @authorService = new Author(serverErrorHandler)
    $scope.sortType     = $scope.privateId
    $scope.sortReverse  = false
    $scope.searchName   = ''

    $scope.list = @authorService.all()

  $scope.find = (id) ->
    @authorService = new Author(serverErrorHandler)
    $scope.mail = @authorService.find(id)

    # emailEnableValue の処理
    if !$scope.mail.email_enable
      $scope.emailEnableValue = false


  $scope.default_media = ->
    @authorService = new Author(serverErrorHandler)
    # console.log(@authorService.default_media())
    $scope.mail = {}
    $scope.mail.media = @authorService.default_media()


  $scope.isEnable = (medium, index) ->
    block = 'block'
#    if index == 3
#      block = 'block'
    if !medium.media_scaffold_enable
      return block + ' label-stop'
    else if medium.enable
      return block + ' label-success'
    else
      return block + ' label-default'

  $scope.mediaStatusStop = (medium, action) ->
    if (action == 'edit' || (action == 'new' && (medium.media_scaffold_enable == false || medium.media_scaffold_enable == undefined))) && !medium.enable
      return 'media-stop'


  $scope.toggleSpoofedEmail = (author) ->
    $scope.emailEnableValue = author.email_enable
    if author.email_enable
      author.spoofed_email = ''

  # authorを追加する
  $scope.addAuthor = (author) ->
    if confirm author.name +  "を追加しますか?"
      @authorService.create(
        'name': author.name,
        'kana': author.kana,
        'private_id': author.private_id,
        'email': author.email,
        'email_enable': author.email_enable,
        'forward_email': author.forward_email,
        'spoofed_email': author.spoofed_email,
        'media_attributes': author.media
      )
      .then (
        ( value ) ->
#         alert('success')
          window.location.href = '/admin/mail/forward'
      )
      .catch( (data, status) ->
        # alert('error')
      )
  $scope.updateAuthor = (author) ->
    #console.log(author)
    if confirm author.name +  "を更新しますか?"
      @authorService.update(
        author,
        'name': author.name,
        'kana': author.kana,
        'private_id': author.private_id,
        'email': author.email,
        'email_enable': author.email_enable,
        'forward_email': author.forward_email,
        'spoofed_email': author.spoofed_email,
        'media_attributes': author.media
      )
      .then (
        ( value ) ->
          # alert('success')
          window.location.href = '/admin/mail/forward'
      )
      .catch( (data, status) ->
        # alert('error')
      )

  $scope.deleteAuthor = (author) ->
    # console.log(author)
    if confirm author.name +  "を削除しますか?"
      @authorService.delete(author)
      $scope.list.splice($scope.list.indexOf(author), 1)

  serverErrorHandler = ->
    alert("サーバーでエラーが発生しました。画面を更新し、もう一度試してください。")

# JQuery
$ ->
  $.ajaxPrefilter( (options, originalOptions, jqXHR) ->
    authToken = $("meta[name=\"csrf-token\"]").attr("content")
    jqXHR.setRequestHeader('X-CSRF-Token', authToken)
  )

  $('#file_hidden').on('change', (e)->
    e.preventDefault()
    formData = new FormData()
    formData.append('import_file', $(this).prop("files")[0])
    $.ajax({
      url: '/api/authors/import',
      type: 'post',
      data: formData,
      processData: false,
      contentType: false,
      dataType: 'json'
    })
    .done (data) ->
      # console.log(data.message)
      $('h4#memberModalLabel').html('インポートが完了しました')
      $('#memberModal .modal-body').html(data.message)
      $('#memberModal').modal('show')
    .fail (data) ->
      # console.log(data.responseJSON.errors)
      errors = data.responseJSON.errors
      console.log(errors);
      # モーダルタイトル
      $('h4#memberModalLabel').html('インポート作業の途中でエラーが発生しました。')
      message = ''

      jQuery.each(errors, (i, val) ->
        message += '<p>' + val[0] + '行目</p>'
      )
      $('#memberModal .modal-body').html(message)
      $('#memberModal').modal('show')
  )
  $('#modal-close').on('click', ()->
    window.location.href = '/admin/mail/forward'
  )

  $('#csv_import').on('click', ()->
    $('#file_hidden').click()
  )

