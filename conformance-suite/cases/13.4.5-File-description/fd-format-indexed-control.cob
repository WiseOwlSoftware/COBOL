      *>--- conformance-case
      *> id: fd-format-indexed-control
      *> rules: [SR-13.4.5.3-5, 2014-SR-13.4.4.2-4,
      *>    2002-SR-13.3.4.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of fd-format-indexed:
      *> the same description entry for a sequential file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420FFIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420ffi.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F FORMAT CHARACTER DATA RECORD VARYING FROM 4 TO 8.
       01  F-REC.
           05  F-KEY PIC X(3).
           05  F-N   PIC 9.
           05  F-T   PIC X OCCURS 0 TO 4 DEPENDING ON F-N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
