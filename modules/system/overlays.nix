{ ... }:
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
                    })
                ];
            })
        ];
    };

}
