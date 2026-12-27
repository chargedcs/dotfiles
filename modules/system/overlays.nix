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
                        # Upstream added SQLAlchemy 2.1 support in opentelemetry-python-contrib#5120.
                        opentelemetry-instrumentation-sqlalchemy = pyPrev.opentelemetry-instrumentation-sqlalchemy.overridePythonAttrs (old: {
                            postPatch = (old.postPatch or "") + lib.optionalString (lib.versionOlder old.version "0.67b0") ''
                                substituteInPlace pyproject.toml src/opentelemetry/instrumentation/sqlalchemy/package.py \
                                    --replace-fail "sqlalchemy >= 1.0.0, < 2.1.0" "sqlalchemy >= 1.0.0, < 2.2.0"
                            '';
                        });
                        # FastAPI 0.162.0 ships built-in telemetry middleware that emits extra spans in these tests.
                        opentelemetry-instrumentation-fastapi = pyPrev.opentelemetry-instrumentation-fastapi.overridePythonAttrs (old: {
                            disabledTests = (old.disabledTests or [ ]) ++ lib.optionals (lib.versionOlder old.version "0.67b0") [
                                "test_sub_app_fastapi_call"
                                "test_uninstrument_app"
                                "test_uninstrument_app_after_instrument"
                                "test_no_instrumentation"
                            ];
                        });
                        # pytest 9.2 removed Item._nodeid (nodeid is now read-only).
                        # Skipping the [single-region] suffix also bypasses nixpkgs' disabledTestPaths entries.
                        chromadb = pyPrev.chromadb.overridePythonAttrs (old: {
                            postPatch = (old.postPatch or "") + lib.optionalString (lib.versionOlder old.version "1.6.0") ''
                                substituteInPlace chromadb/test/conftest.py \
                                    --replace-fail 'if hasattr(item, "iter_markers"):' 'if hasattr(item, "iter_markers") and hasattr(item, "_nodeid"):'
                            '';
                            disabledTestPaths = (old.disabledTestPaths or [ ]) ++ lib.optionals (lib.versionOlder old.version "1.6.0") [
                                "chromadb/test/property/test_add_mcmr.py"
                            ];
                        });
                    })
                ];
            })
        ];
    };

}
