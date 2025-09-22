const app = angular.module('otomail', ['ui.bootstrap', 'ngResource', 'ngRoute', 'ngMessages', 'oitozero.ngSweetAlert']);

app.config(['$httpProvider', function ($httpProvider) {
  const csrfMeta = document.querySelector('meta[name="csrf-token"]');
  if (csrfMeta) {
    $httpProvider.defaults.headers.common['X-CSRF-TOKEN'] = csrfMeta.getAttribute('content');
  }
}]);

function buildUniqueValidator($http, attribute) {
  return {
    restrict: 'A',
    require: 'ngModel',
    link(scope, element, attrs, ngModel) {
      ngModel.$validators.unique = () => true;

      element.on('blur', () => {
        const id = attrs.id || 0;
        const value = element.val();
        if (!ngModel || !value) {
          return;
        }

        const payload = { author: { id: id } };
        payload.author[attribute] = value;

        $http.post('/api/authors/valid_unique', payload)
          .then(() => ngModel.$setValidity('unique', true))
          .catch(() => ngModel.$setValidity('unique', false));
      });
    }
  };
}

app.directive('emailUniqueValidator', ['$http', function ($http) {
  return buildUniqueValidator($http, 'email');
}]);

app.directive('pidUniqueValidator', ['$http', function ($http) {
  return buildUniqueValidator($http, 'private_id');
}]);
