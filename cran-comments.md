
## Submission

This is the initial CRAN submission of simInference, version 0.2.0.

## Test environments

- Local Windows 10 (64-bit), R 4.4.2.
- Win-builder, R-release.
- Win-builder, R-devel.
- GitHub Actions, Ubuntu Linux, R-release.
- GitHub Actions, Ubuntu Linux, R-devel.
- GitHub Actions, macOS, R-release.
- GitHub Actions, Windows, R-release.

## R CMD check results

Local Windows (final source package):
0 errors | 0 warnings | 2 NOTEs

The first NOTE concerns the initial CRAN submission:

    New submission

The second NOTE concerns current-time verification:

    checking for future file timestamps ... NOTE
    unable to verify current time

The second NOTE appears to be related to the local checking
environment.

Win-builder (R-release and R-devel):
0 errors | 0 warnings | 1 NOTE

The NOTE concerns the initial CRAN submission:

    New submission

GitHub Actions (all four environments):
0 errors | 0 warnings | 0 NOTEs

## Automated testing

All 268 automated test expectations passed locally and across
all four GitHub Actions environments, with no failures,
warnings, or skipped tests.

## Downstream dependencies

This is a new CRAN submission with no existing CRAN reverse
dependencies.
