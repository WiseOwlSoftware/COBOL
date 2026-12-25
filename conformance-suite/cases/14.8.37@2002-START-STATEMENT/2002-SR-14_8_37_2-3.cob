      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-3
      *> rules: [SR-14.9.41.3-3, 2014-SR-14.9.37.2-3,
      *>    2002-SR-14.8.37.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_8_37_2-3-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR3. The KEY phrase of the marked START
      *> statement has the relational operator IS NOT EQUAL TO, the
      *> first of the two the rule excepts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STNEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "STNEQ.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  RKEY PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RFILE
           MOVE "AAAA" TO RREC
           WRITE RREC INVALID KEY CONTINUE END-WRITE
           CLOSE RFILE
           OPEN INPUT RFILE
<<         START RFILE KEY IS NOT EQUAL TO RKEY
               INVALID KEY CONTINUE
           END-START
           CLOSE RFILE
           DISPLAY "DONE"
           STOP RUN.
