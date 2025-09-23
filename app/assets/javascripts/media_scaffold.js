const mediaApp = angular.module('otomail');

mediaApp.factory('MediaScaffold', ['$resource', function ($resource) {
  class MediaScaffold {
    constructor(errorHandler) {
      this.service = $resource('/api/media_scaffolds/:id', { id: '@id' }, { update: { method: 'PUT' } });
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

    create(attrs) {
      const request = new this.service({ media_scaffold: attrs });
      request.$save((mediaScaffold) => {
        attrs.id = mediaScaffold.id;
      }, this.errorHandler);
      return attrs;
    }

    delete(mediaScaffold) {
      const request = new this.service();
      request.$delete({ id: mediaScaffold.id }, () => null, this.errorHandler);
      return request.$promise;
    }

    update(mediaScaffold, attrs) {
      const request = new this.service({ media_scaffold: attrs });
      request.$update({ id: mediaScaffold.id }, () => null, this.errorHandler);
      return request.$promise;
    }
  }

  return MediaScaffold;
}]);

mediaApp.controller('MediaScaffoldController', ['$scope', 'MediaScaffold', function ($scope, MediaScaffold) {
  function buildService() {
    return new MediaScaffold(serverErrorHandler);
  }

  $scope.init = function () {
    const service = buildService();
    $scope.list = service.all();
  };

  $scope.find = function (id) {
    const service = buildService();
    $scope.media_scaffold = service.find(id, (list) => list);
  };

  $scope.addMediaScaffold = function (mediaScaffold) {
    if (confirm(`${mediaScaffold.name}を追加しますか?`)) {
      const service = buildService();
      const created = service.create({
        name: mediaScaffold.name,
        icon: mediaScaffold.icon,
        time_span: mediaScaffold.time_span,
        max_characters: mediaScaffold.max_characters,
        email: mediaScaffold.email,
        enable: mediaScaffold.enable
      });

      if (!created.enable) {
        created.enable = false;
      }

      if (created) {
        $scope.list.unshift(created);
        $scope.media_scaffold.name = '';
        $scope.media_scaffold.icon = '';
        $scope.media_scaffold.email = '';
        $scope.media_scaffold.time_span = 0;
        $scope.media_scaffold.max_characters = 9999;
        $scope.media_scaffold.enable = true;
      }
    }
  };

  $scope.updateMediaScaffold = function (mediaScaffold) {
    if (confirm(`${mediaScaffold.name}を更新しますか?`)) {
      const service = buildService();
      service.update(mediaScaffold, {
        name: mediaScaffold.name,
        icon: mediaScaffold.icon,
        time_span: mediaScaffold.time_span,
        max_characters: mediaScaffold.max_characters,
        email: mediaScaffold.email,
        enable: mediaScaffold.enable
      }).then(() => {
        window.location.href = '/admin/media_scaffold/index';
      }).catch(() => {
        alert('error');
      });
    }
  };

  $scope.toggleMediaScaffold = function (mediaScaffold) {
    const service = buildService();
    service.update(mediaScaffold, { enable: mediaScaffold.enable });
  };

  $scope.deleteMediaScaffold = function (mediaScaffold) {
    if (confirm(`${mediaScaffold.name}を削除しますか?`)) {
      const service = buildService();
      service.delete(mediaScaffold);
      const index = $scope.list.indexOf(mediaScaffold);
      if (index >= 0) {
        $scope.list.splice(index, 1);
      }
    }
  };

  function serverErrorHandler() {
    alert('サーバーでエラーが発生しました。画面を更新し、もう一度試してください。');
  }
}]);
