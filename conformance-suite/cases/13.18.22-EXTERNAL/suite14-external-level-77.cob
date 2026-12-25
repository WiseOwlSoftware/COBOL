      *>--- conformance-case
      *> id: suite14-external-level-77
      *> rules: [SR-13.18.22.3-1, 2014-SR-13.18.22.2-1,
      *>    2002-SR-13.16.20.2-1, 1985-SR-X.4.3.3-2,
      *>    1985-SR-X.4.5.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: suite14_external_level_1
      *> source-format: fixed
      *>---
      *> §2014:13.18.22.2 SR1: "The EXTERNAL clause may be specified
      *> only in file description entries or in level 1 data description
      *> entries in the working-storage section."
      *> The EXTERNAL clause stands in an entry of level 77, which is
      *> neither a record description entry nor of level 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1L7BKUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     77 X-A PIC X(3) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X-A
           DISPLAY X-A
           STOP RUN.
