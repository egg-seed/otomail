const mailApp = angular.module('otomail');

mailApp.factory('Author', ['$resource', function ($resource) {
  class Author {
    constructor(errorHandler) {
      this.service = $resource('/api/authors/:id', { id: '@id' }, { update: { method: 'PUT' } });
      this.errorHandler = errorHandler;
    }

    all() {
      return this.service.query(() => null, this.errorHandler);
    }

    find(id, successHandler) {
      return this.service.get({ id }, (list) => {
        if (successHandler) {
          successHandler(list);
        }
        return list;
      }, this.errorHandler);
    }

    default_media() {
      return $resource('/api/media_scaffolds/default_media', {}, {
        names: { method: 'GET', isArray: true }
      }).query(() => null, this.errorHandler);
    }

    create(attrs) {
      const request = new this.service({ author: attrs });
      request.$save((author) => {
        attrs.id = author.id;
      }, this.errorHandler);
      return request.$promise;
    }

    delete(author) {
      const request = new this.service();
      request.$delete({ id: author.id }, () => null, this.errorHandler);
      return request.$promise;
    }

    update(author, attrs) {
      const request = new this.service({ author: attrs });
      request.$update({ id: author.id }, () => null, this.errorHandler);
      return request.$promise;
    }
  }

  return Author;
}]);

mailApp.controller('AuthorController', ['$scope', 'Author', function ($scope, Author) {
  $scope.emailEnableValue = true;

  $scope.privateId = function (author) {
    const privateId = author.private_id;
    return (`0000000000000000000000000000000${privateId}`).slice(-32);
  };

  function buildService() {
    return new Author(serverErrorHandler);
  }

  $scope.init = function () {
    const service = buildService();
    $scope.sortType = $scope.privateId;
    $scope.sortReverse = false;
    $scope.searchName = '';
    $scope.list = service.all();
  };

  $scope.find = function (id) {
    const service = buildService();
    $scope.mail = service.find(id, (list) => list);
    if ($scope.mail && !$scope.mail.email_enable) {
      $scope.emailEnableValue = false;
    } else {
      $scope.emailEnableValue = true;
    }
  };

  $scope.default_media = function () {
    const service = buildService();
    $scope.mail = {};
    $scope.mail.media = service.default_media();
  };

  $scope.isEnable = function (medium) {
    const block = 'block';
    if (!medium.media_scaffold_enable) {
      return `${block} label-stop`;
    }
    if (medium.enable) {
      return `${block} label-success`;
    }
    return `${block} label-default`;
  };

  $scope.mediaStatusStop = function (medium, action) {
    if ((action === 'edit' || (action === 'new' && (medium.media_scaffold_enable === false || medium.media_scaffold_enable === undefined))) && !medium.enable) {
      return 'media-stop';
    }
    return '';
  };

  $scope.toggleSpoofedEmail = function (author) {
    $scope.emailEnableValue = author.email_enable;
    if (author.email_enable) {
      author.spoofed_email = '';
    }
  };

  $scope.addAuthor = function (author) {
    if (confirm(`${author.name}を追加しますか?`)) {
      const service = buildService();
      service.create({
        name: author.name,
        kana: author.kana,
        private_id: author.private_id,
        email: author.email,
        email_enable: author.email_enable,
        forward_email: author.forward_email,
        spoofed_email: author.spoofed_email,
        media_attributes: author.media
      }).then(() => {
        window.location.href = '/admin/mail/forward';
      }).catch(() => {});
    }
  };

  $scope.updateAuthor = function (author) {
    if (confirm(`${author.name}を更新しますか?`)) {
      const service = buildService();
      service.update(author, {
        name: author.name,
        kana: author.kana,
        private_id: author.private_id,
        email: author.email,
        email_enable: author.email_enable,
        forward_email: author.forward_email,
        spoofed_email: author.spoofed_email,
        media_attributes: author.media
      }).then(() => {
        window.location.href = '/admin/mail/forward';
      }).catch(() => {});
    }
  };

  $scope.deleteAuthor = function (author) {
    if (confirm(`${author.name}を削除しますか?`)) {
      const service = buildService();
      service.delete(author);
      const index = $scope.list.indexOf(author);
      if (index >= 0) {
        $scope.list.splice(index, 1);
      }
    }
  };

  function serverErrorHandler() {
    alert('サーバーでエラーが発生しました。画面を更新し、もう一度試してください。');
  }
}]);

$(document).ready(function () {
  $.ajaxPrefilter((options, originalOptions, jqXHR) => {
    const authToken = $('meta[name="csrf-token"]').attr('content');
    if (authToken) {
      jqXHR.setRequestHeader('X-CSRF-Token', authToken);
    }
  });

  $('#file_hidden').on('change', function (e) {
    e.preventDefault();
    const formData = new FormData();
    const file = $(this).prop('files')[0];
    if (!file) {
      return;
    }
    formData.append('import_file', file);

    $.ajax({
      url: '/api/authors/import',
      type: 'post',
      data: formData,
      processData: false,
      contentType: false,
      dataType: 'json'
    })
      .done((data) => {
        $('h4#memberModalLabel').html('インポートが完了しました');
        $('#memberModal .modal-body').html(data.message);
        $('#memberModal').modal('show');
      })
      .fail((data) => {
        const errors = data.responseJSON && data.responseJSON.errors ? data.responseJSON.errors : [];
        $('h4#memberModalLabel').html('インポート作業の途中でエラーが発生しました。');
        let message = '';
        $.each(errors, (_i, val) => {
          message += `<p>${val[0]}行目</p>`;
        });
        $('#memberModal .modal-body').html(message);
        $('#memberModal').modal('show');
      });
  });

  $('#modal-close').on('click', () => {
    window.location.href = '/admin/mail/forward';
  });

  $('#csv_import').on('click', () => {
    $('#file_hidden').click();
  });
});
