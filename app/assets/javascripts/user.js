const userApp = angular.module('otomail');

userApp.factory('User', ['$resource', function ($resource) {
  class User {
    constructor(errorHandler) {
      this.service = $resource('/api/users/:id', { id: '@id' }, { update: { method: 'PUT' } });
      this.errorHandler = errorHandler;
    }

    all() {
      return this.service.query(() => null, this.errorHandler);
    }

    create(attrs) {
      const request = new this.service({ user: attrs });
      request.$save((user) => {
        attrs.id = user.id;
      }, this.errorHandler);
      return attrs;
    }

    delete(user) {
      const request = new this.service();
      request.$delete({ id: user.id }, () => null, this.errorHandler);
      return request.$promise;
    }

    update(user, attrs) {
      const request = new this.service({ user: attrs });
      request.$update({ id: user.id }, () => null, this.errorHandler);
      return request.$promise;
    }
  }

  return User;
}]);

userApp.controller('UserController', ['$scope', 'User', function ($scope, User) {
  function buildService() {
    return new User(serverErrorHandler);
  }

  $scope.init = function () {
    const service = buildService();
    $scope.list = service.all();
    $scope.roles = [
      { role: 'admin', name: '管理者' },
      { role: 'write', name: '更新' },
      { role: 'read', name: '閲覧' }
    ];
  };

  $scope.addUser = function (user) {
    for (let i = 0; i < $scope.list.length; i += 1) {
      const current = $scope.list[i];
      if ($.trim(user.name) === current.name) {
        alert('その名前は既に使用されています');
        return;
      }
    }

    if (confirm(`${user.name}を追加しますか?`)) {
      const service = buildService();
      const created = service.create({
        name: $.trim(user.name),
        email: $.trim(user.email),
        role: user.role,
        password: user.password
      });

      if (created.name && created.email && created.password && created.role) {
        $scope.list.unshift(created);
        $scope.user = '';
      }
    }
  };

  $scope.updateUser = function (user) {
    for (let i = 0; i < $scope.list.length; i += 1) {
      const current = $scope.list[i];
      if (current.id !== user.id && $.trim(user.name) === current.name) {
        alert('その名前は既に使用されています');
        return;
      }
    }

    if (confirm(`${user.name}を更新しますか?`)) {
      const service = buildService();
      service.update(user, {
        name: $.trim(user.name),
        email: $.trim(user.email),
        role: user.role,
        password: user.password
      });
    }
  };

  $scope.deleteUser = function (user) {
    if (confirm(`${user.name}を削除しますか?`)) {
      const service = buildService();
      service.delete(user);
      const index = $scope.list.indexOf(user);
      if (index >= 0) {
        $scope.list.splice(index, 1);
      }
    }
  };

  function serverErrorHandler() {
    alert('サーバーでエラーが発生しました。画面を更新し、もう一度試してください。');
  }
}]);
