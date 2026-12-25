      *>--- conformance-case
      *> id: w-contained-record-of-local-file
      *> rules: [SR-14.9.51.3-21, 2014-SR-14.9.47.2-20]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: write-contained-record-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3: "If record-name-1 is defined in a containing
      *> program and is referenced in a contained program, the file
      *> description entry for the file-name associated with
      *> record-name-1 shall contain a GLOBAL clause." The marked line
      *> breaks it: the file description entry of F1 has no GLOBAL
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WGLF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4WGLFF1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT F1.
           CALL "C4WGLFI".
           CLOSE F1.
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WGLFI.
       PROCEDURE DIVISION.
       M.
           MOVE "INNER" TO R1.
<<         WRITE R1.
           EXIT PROGRAM.
       END PROGRAM C4WGLFI.
       END PROGRAM C4WGLF.
