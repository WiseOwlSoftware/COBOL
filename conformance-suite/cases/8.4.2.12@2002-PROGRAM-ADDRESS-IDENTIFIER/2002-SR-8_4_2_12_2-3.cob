      *>--- conformance-case
      *> id: 2002-SR-8_4_2_12_2-3
      *> rules: [2002-SR-8.4.2.12.2-3, 2014-FMT-8.4.2.13.1,
      *>    2002-FMT-8.4.2.12.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.12.2 SR3 (Program-address-identifier). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: The first runnable program is SUBP, which DISPLAYs
      *> IN SUBP and ends with GOBACK. Which program the operating
      *> system activates first is not fixed by the 2002 text; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP-PROTO AS "SUBP" IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM SUBP-PROTO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBP-PROTO AS "SUBP".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO NULL
           SET PP TO ADDRESS OF PROGRAM SUBP-PROTO
           IF PP NOT = NULL
               DISPLAY "NOT NULL"
           ELSE
               DISPLAY "NULL"
           END-IF
           CALL PP
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBP"
           GOBACK.
       END PROGRAM SUBP.
