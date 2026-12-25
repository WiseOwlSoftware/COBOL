      *>--- conformance-case
      *> id: write-contained-external-record-refusal-control
      *> rules: [SR-14.9.51.3-21, 2014-SR-14.9.47.2-20]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The legal twin of a contained WRITE of a record of an external
      *> file whose entry is not global (ISO 14.9.51.3 SR21): here the
      *> file description entry that holds the record has a GLOBAL
      *> clause. The contained program also describes the external file
      *> itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WXOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c4wext.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS EXTERNAL IS GLOBAL.
       01 R1 PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT F1.
           CALL "C4WXOKI".
           CLOSE F1.
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WXOKI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c4wext.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS EXTERNAL.
       01 R2 PIC X(5).
       PROCEDURE DIVISION.
       M.
           MOVE "INNER" TO R1.
<<         WRITE R1.
           EXIT PROGRAM.
       END PROGRAM C4WXOKI.
       END PROGRAM C4WXOK.
