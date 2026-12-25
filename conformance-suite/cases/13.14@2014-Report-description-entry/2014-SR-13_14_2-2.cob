      *>--- conformance-case
      *> id: 2014-SR-13_14_2-2
      *> rules: [2002-SR-13.12.2-2, 2014-SR-13.14.2-2, SR-13.14.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.14.2 SR2 (§2002:13.12.2 SR2, §2023:13.14.3 SR2): "The
      *> clauses that follow report-name-1 may appear in any order."
      *> The four clauses stand in the reverse of the order in which
      *> the format prints them: PAGE, CONTROL, CODE, GLOBAL. The
      *> report runs, and its page is page 1. Fails if one of the
      *> clauses has a fixed place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDREV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTF ASSIGN TO "rdrev.txt".
       DATA DIVISION.
       FILE SECTION.
       FD OUTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 PC-E PIC Z9.
       REPORT SECTION.
       RD R1
           PAGE LIMIT 20 LINES
           CONTROL IS FINAL
           CODE IS "XX"
           IS GLOBAL.
       01 DET TYPE DE.
           02 LINE PLUS 1.
               03 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           OPEN OUTPUT OUTF
           INITIATE R1
           GENERATE DET
           MOVE PAGE-COUNTER TO PC-E
           DISPLAY "PAGE " PC-E
           TERMINATE R1
           CLOSE OUTF
           STOP RUN.
