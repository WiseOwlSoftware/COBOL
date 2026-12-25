      *>--- conformance-case
      *> id: sd-without-a-file-control-entry-ok
      *> rules: [2002-SR-13.3.5.2-1, 2014-SR-13.4.5.2-1, SR-13.4.6.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of sd-without-a-file-control-entry:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDNOSEL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S9 ASSIGN TO "SDNOSEL-C.srt".
           SELECT F ASSIGN TO "SDNOSEL-C.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  S9.
       01  S9-REC PIC X(4).
       FD  F.
       01  F-REC PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
