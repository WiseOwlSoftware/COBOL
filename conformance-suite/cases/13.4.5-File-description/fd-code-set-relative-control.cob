      *>--- conformance-case
      *> id: fd-code-set-relative-control
      *> rules: [SR-13.4.5.3-5, 2014-SR-13.4.4.2-4,
      *>    2002-SR-13.3.4.2-4, 1985-SR-X.4.2.3-2]
      *> accept: {from: 85}
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> The control of fd-code-set-relative:
      *> the same description entry for a sequential file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420FCRK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-SET IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420fcr.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS A-SET.
       01  F-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
