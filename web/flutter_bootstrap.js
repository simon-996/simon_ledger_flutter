{{flutter_js}}
{{flutter_build_config}}

(function () {
  var startup = window.ledgerWebStartup;

  function advance(phase) {
    if (startup) {
      startup.advance(phase);
    }
  }

  function fail(phase) {
    if (startup) {
      startup.fail(phase);
    }
  }

  advance('bootstrap');

  var loadResult;
  try {
    loadResult = _flutter.loader.load({
      serviceWorkerSettings: {
        serviceWorkerVersion: {{flutter_service_worker_version}}
      },
      onEntrypointLoaded: async function (engineInitializer) {
        advance('engine');
        var appRunner;
        try {
          appRunner = await engineInitializer.initializeEngine();
        } catch (error) {
          fail('engine');
          throw error;
        }
        advance('app');
        try {
          await appRunner.runApp();
        } catch (error) {
          fail('app');
          throw error;
        }
      }
    });
  } catch (error) {
    fail('bootstrap');
    throw error;
  }

  if (loadResult && typeof loadResult.catch === 'function') {
    loadResult.catch(function (error) {
      fail(startup && startup.phase ? startup.phase : 'bootstrap');
      console.error('[ledger-startup] bootstrap load failed', error);
    });
  }
})();
