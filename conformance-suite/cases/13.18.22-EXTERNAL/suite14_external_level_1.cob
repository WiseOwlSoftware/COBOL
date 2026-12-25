      *>--- conformance-case
      *> id: suite14_external_level_1
      *> rules: [SR-13.18.22.3-1, 2014-SR-13.18.22.2-1,
      *>    2002-SR-13.16.20.2-1, FMT-13.18.22.2, 1985-SR-X.4.3.3-2,
      *>    1985-SR-X.4.5.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:13.18.22.2 SR1: "The EXTERNAL clause may be specified
      *> only in file description entries or in level 1 data description
      *> entries in the working-storage section."
      *> The EXTERNAL clause stands in a level 1 entry of the
      *> working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1U37VY6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-REC EXTERNAL.
          05 X-A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X-A
           DISPLAY X-REC
           STOP RUN.
