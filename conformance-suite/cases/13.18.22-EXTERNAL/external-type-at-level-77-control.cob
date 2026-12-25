      *>--- conformance-case
      *> id: external-type-at-level-77-control
      *> rules: [GR-13.18.22.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of external-type-at-level-77: the type declaration
      *> has no EXTERNAL clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTT77K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF PIC X(4).
       77  C TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "DATA" TO C
           DISPLAY C
           STOP RUN.
