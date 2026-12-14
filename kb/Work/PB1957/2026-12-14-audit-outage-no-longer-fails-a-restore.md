## 2026-12-14: row 10's outage, the audit's half no longer fails a restore (kb/Work PB7165)

Row 10 holds that "a newly published advisory (NU1901-NU1904) or a nuget.org outage fails CI only". An outage failed a
restore in two ways, and one of them is gone.

- **The audit could not reach nuget.org (NU1900).** A CI job caches its packages (`~/.nuget/packages`), not NuGet's HTTP
  cache, so every job's audit asks nuget.org for its vulnerability data. With every warning an error, an outage failed
  every job's restore with error NU1900. NU1900 is a warning now (`WarningsNotAsErrors` beside `TreatWarningsAsErrors` in
  `Directory.Build.props`; DESIGN-test-build-ci.md section 1.4), so a job whose package cache hit exactly restores and
  builds through an outage, with warning NU1900 in its log. `RestoreAuditDriftTests` replays it on every host.
- **A package to download (NU1301).** Unchanged: a job whose package cache missed, or hit only a prefix, needs nuget.org
  for the packages it lacks, and an outage fails it with NU1301, which names the source.

The advisory half is unchanged by design: what the audit finds (NU1901 to NU1904) stays an error, so a newly published
advisory still fails CI first (the local gates' incremental builds skip the restore). The staged builds of the
build-graph tests met the same NU1900 on this host on 2026-12-14, two of them at about 12:00Z, while nuget.org answered a
minute later. They audit nothing now and make no network request.
