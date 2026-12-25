      *>--- conformance-case
      *> id: fd-indexed-without-a-record-ok
      *> rules: [2002-SR-13.3.4.2-6, 2014-SR-13.4.4.2-6, SR-13.4.5.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of fd-indexed-without-a-record:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDIXNORC-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FDIXNORC-C.dat" ORGANIZATION INDEXED
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 10 CHARACTERS.
       01  R.
           05  K PIC X(4).
           05  FILLER PIC X(6).
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
