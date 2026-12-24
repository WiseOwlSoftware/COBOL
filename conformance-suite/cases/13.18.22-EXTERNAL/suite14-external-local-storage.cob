      *>--- conformance-case
      *> id: suite14-external-local-storage
      *> rules: [SR-13.18.22.3-1, 2014-SR-13.18.22.2-1,
      *>    2002-SR-13.16.20.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_external_level_1
      *> source-format: fixed
      *>---
      *> §2014:13.18.22.2 SR1: "The EXTERNAL clause may be specified
      *> only in file description entries or in level 1 data description
      *> entries in the working-storage section."
      *> The EXTERNAL clause stands in a level 1 entry of the
      *> local-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1YS2VJP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X.
       LOCAL-STORAGE SECTION.
<<     01 X-A PIC X(3) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X-A
           DISPLAY X-A
           STOP RUN.
