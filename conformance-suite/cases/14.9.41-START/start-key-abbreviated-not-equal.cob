      *>--- conformance-case
      *> id: start-key-abbreviated-not-equal
      *> rules: [SR-14.9.41.3-3, 2014-SR-14.9.37.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: start-key-abbreviated-not-equal-control
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR3 (§2014:14.9.37.2 SR3): the relational
      *> operator of the KEY phrase is one of the general-relation format
      *> "with the exception of the relational operators 'IS NOT EQUAL
      *> TO' or 'IS NOT='". "<> is an abbreviation for NOT EQUAL"
      *> (§2023:8.7.5.2 SR11), so IS <> is that operator.
      *> Fails if only the spellings with the word NOT are refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STNEA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "STNEA.DAT"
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
<<         START RFILE KEY IS <> RKEY
               INVALID KEY CONTINUE
           END-START
           CLOSE RFILE
           DISPLAY "DONE"
           STOP RUN.
