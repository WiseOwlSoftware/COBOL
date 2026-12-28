- **D-IO-STATUS-37-AUTHORITY — I-O status '37' insufficient authority on OPEN/DELETE FILE (§2023:9.1.13.6 GR6b; E.2 item 18)**: emitted at all
  editions. The spec permits it ("may") and marks detection processor-dependent; E.2 item 18 is a clarification
  that it is allowed, not a 2023 introduction — so it is reported below 2023 too. **Wise Owl COBOL asks the host whether the file is present, missing or
  refused, and does not wait for the open itself to fail.** A missing file or directory is §2023:9.1.13.6 GR5's '35'; a file the host does not
  let the user see is '37' (§2023:14.9.27.4 GR3), never reported as missing. The question is asked
  for INPUT/I-O/EXTEND — OUTPUT is excluded because GR18 makes it a creation that never consults presence, so a
  writable-but-unlistable directory still accepts a new file — and DELETE FILE asks it too,
  for §2023:14.9.10.4 GR14/GR16. A refusal that shows only when the host opens the file is '37' as well. <!-- maintainers: `HostFile.Probe` asks
  the host with `File.GetAttributes` (`FileNotFoundException`/`DirectoryNotFoundException` against `UnauthorizedAccessException`); `File.Exists` collapses both to
  `false` and is banned throughout `Runtime/IO` for that reason. Asked by `FileConnector.Open` and `DeleteFileStatement.Execute`; `Open`'s `catch` maps
  `UnauthorizedAccessException`. Witnesses: `unit:FileAuthorityPresenceTests` (a real DACL/mode denial — the corpus runner has
  no way to express the precondition) and `conformance:cases/9.1.13.6-Permanent-error-condition-with-unsuccessful-completion/pb323_open_presence_arms` for the probe's other two
  answers. -->
