- **D-IO-STATUS-37-WRITE — I-O status '37' write capability on OPEN (§2023:14.9.27.4 GR16; §2023:9.1.13.6 GR6a)**: emitted at all editions,
  for every organization. Presence and *capability* are two questions and a file answers them differently: a
  read-only file is present and can be seen, yet GR16 requires '37' when *"the file does not
  support"* the statements the I-O mode permits, and §2023:9.1.13.6 GR6a.1 requires the same for EXTEND and
  OUTPUT. **The question is asked once, in the OPEN contract, the same for every organization**: for I-O, EXTEND and OUTPUT on a
  file that is present, before the file is opened for the program. It is asked by a real open for writing, with nothing written, because a read-only attribute, a mode bit and a deny-write ACE are
  three mechanisms with one consequence, and GR25 (*"the file is not affected"*) leaves content and timestamp
  untouched either way. INPUT is deliberately excluded — a read-only file supports every statement Table 20
  permits in the input mode, and item 6 a) 3.'s read-capability question is answered by the first read of the file, which the
  OPEN makes itself. <!-- maintainers: `FileConnector.Open` calls `HostFile.PermitsWrite` before `OpenCore` (`FileMode.Open`, `FileAccess.Write`, `FileShare.ReadWrite`);
  `FilePresence.Present`. Witnesses: `unit:FileAuthorityPresenceTests` (the nine cells — three organizations × I-O/EXTEND/
  OUTPUT — plus the INPUT and writable-file over-fire guards). -->
