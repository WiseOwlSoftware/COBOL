      *>--- conformance-case
      *> id: suite02_local_storage_section_without_entries
      *> rules: [FMT-13.2.1, 2014-FMT-13.2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.2.1 (§2014:13.2.1 the same): the entries of the
      *> local-storage section stand in brackets, so its header may
      *> stand alone. Fails if the header without an entry is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BESL.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NO ENTRY"
           STOP RUN.
