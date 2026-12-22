      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_7_2-1-2
      *> rules: [2014-SR-8.8.4.1.7.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.7.2 SR1 (Omitted-argument condition). A refusal:
      *> the rule forbids line 25 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1686 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r7 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D32N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "D32OUT" AS NESTED USING OMITTED
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. D32OUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P IS GLOBAL PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL P.
       MAIN-PARA.
           CALL "D32IN" AS NESTED USING OMITTED
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. D32IN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL R.
       MAIN-PARA.
           IF P IS OMITTED
               DISPLAY "OMITTED"
           END-IF
           GOBACK.
       END PROGRAM D32IN.
       END PROGRAM D32OUT.
       END PROGRAM D32N.
