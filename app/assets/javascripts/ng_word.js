const ngApp = angular.module('otomail');

ngApp.factory('NgWord', ['$resource', function ($resource) {
  class NgWord {
    constructor(errorHandler) {
      this.service = $resource('/api/ng_words/:id', { id: '@id' }, { update: { method: 'PUT' } });
      this.errorHandler = errorHandler;
    }

    all() {
      return this.service.query(() => null, this.errorHandler);
    }

    create(attrs) {
      const request = new this.service({ ng_word: attrs });
      request.$save((ngWord) => {
        attrs.id = ngWord.id;
      }, this.errorHandler);
      return attrs;
    }

    delete(ngWord) {
      const request = new this.service();
      request.$delete({ id: ngWord.id }, () => null, this.errorHandler);
      return request.$promise;
    }

    update(ngWord, attrs) {
      const request = new this.service({ ng_word: attrs });
      request.$update({ id: ngWord.id }, () => null, this.errorHandler);
      return request.$promise;
    }
  }

  return NgWord;
}]);

ngApp.controller('NgWordController', ['$scope', 'NgWord', function ($scope, NgWord) {
  function buildService() {
    return new NgWord(serverErrorHandler);
  }

  $scope.init = function () {
    const service = buildService();
    $scope.list = service.all();
  };

  $scope.addNgWord = function (str, otherStr) {
    if (confirm(`${str}を追加しますか?`)) {
      const trimmedStr = $.trim(str);
      const trimmedOtherStr = $.trim(otherStr);
      const service = buildService();
      const ngWord = service.create({ str: trimmedStr, other_str: trimmedOtherStr });
      if (trimmedStr && trimmedOtherStr) {
        $scope.list.unshift(ngWord);
        $scope.str = '';
        $scope.other_str = '';
      }
    }
  };

  $scope.updateNgWord = function (ngWord) {
    if (confirm(`${ngWord.str}を更新しますか?`)) {
      const service = buildService();
      service.update(ngWord, { str: ngWord.str, other_str: ngWord.other_str });
    }
  };

  $scope.deleteNgWord = function (ngWord) {
    if (confirm(`${ngWord.str}を削除しますか?`)) {
      const service = buildService();
      service.delete(ngWord);
      const index = $scope.list.indexOf(ngWord);
      if (index >= 0) {
        $scope.list.splice(index, 1);
      }
    }
  };

  function serverErrorHandler() {
    alert('サーバーでエラーが発生しました。画面を更新し、もう一度試してください。');
  }
}]);
