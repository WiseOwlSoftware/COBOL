      *>--- conformance-case
      *> id: open-extend-multiple-file-reel
      *> rules: [1985-SR-VII.4.3.3-2]
      *> requires: [A.3-34, multiple-file-tape-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: open-extend-multiple-file-reel-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPMFR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opmfr.dat".
           SELECT G ASSIGN TO "opmfrg.dat".
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS F G.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       FD  G.
       01  S PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         OPEN EXTEND F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
