document.addEventListener('DOMContentLoaded', () => {
  $('.input').on('focusin', function () {
    $(this).find('span').animate({ opacity: '0' }, 200);
  });

  $('.input').on('focusout', function () {
    $(this).find('span').animate({ opacity: '1' }, 300);
  });
});
