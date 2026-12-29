{ lib, ... }:
{
    nixpkgs = {
        config = {
            allowUnfree = true; # allow nonfree :(

            # 25/10/2026 error being ignored
            problems.handlers = {
                posthog.broken = "ignore"; # or "warn"
            };
        };

        overlays = [
            (final: prev: {
                pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
                    (pyFinal: pyPrev: {
                        posthog = pyPrev.posthog.overridePythonAttrs (_: { doCheck = false; });
                        # FastAPI 0.162.0 ships built-in telemetry middleware that emits extra spans in these tests.
                        opentelemetry-instrumentation-fastapi = pyPrev.opentelemetry-instrumentation-fastapi.overridePythonAttrs (old: {
                            disabledTests = (old.disabledTests or [ ]) ++ lib.optionals (lib.versionOlder old.version "0.67b0") [
                                "test_sub_app_fastapi_call"
                                "test_uninstrument_app"
                                "test_uninstrument_app_after_instrument"
                                "test_no_instrumentation"
                            ];
                        });
                    })
                ];
            })
        ];
    };

}
