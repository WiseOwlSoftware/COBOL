      *>--- conformance-case
      *> id: linkage_record_without_global
      *> rules: [1985-SR-X.4.6.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of global-clause-in-the-linkage-section: the same
      *> program with the violation removed (the record of the linkage
      *> section has no GLOBAL clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C204.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
