# Place all the behaviors and hooks related to the matching controller here.
# All this logic will automatically be available in application.js.
# You can use CoffeeScript in this file: http://coffeescript.org/
$ ->
  $(".input").focusin ->
    $( @ ).find( "span" ).animate({"opacity":"0"}, 200)
  $( ".input" ).focusout ->
    $( @ ).find( "span" ).animate({"opacity":"1"}, 300)

