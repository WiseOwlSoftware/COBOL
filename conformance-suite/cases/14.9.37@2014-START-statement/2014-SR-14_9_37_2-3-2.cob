      *>--- conformance-case
      *> id: 2014-SR-14_9_37_2-3-2
      *> rules: [SR-14.9.41.3-3, 2014-SR-14.9.37.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-14_9_37_2-3-2-control
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR3 excepts the relational operator IS NOT
      *> EQUAL TO. The marked START statement writes its abbreviation:
      *> "<> is an abbreviation for NOT EQUAL" (§2023:8.7.5.2 SR11), and
      *> a word and its abbreviation "may be written interchangeably and
      *> have the same meaning" (§2023:5.3.2). The operator is not in
      *> the 2002 text.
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
