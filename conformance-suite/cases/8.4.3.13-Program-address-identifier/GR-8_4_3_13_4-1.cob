      *>--- conformance-case
      *> id: GR-8_4_3_13_4-1
      *> rules: [GR-8.4.3.13.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.13.4 GR1 (Program-address-identifier). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP1 USAGE PROGRAM-POINTER.
       01 PP2 USAGE PROGRAM-POINTER.
       01 WS-NAME PIC X(4) VALUE "SUBP".
       PROCEDURE DIVISION.
           SET PP1 TO ADDRESS OF PROGRAM "SUBP"
           SET PP2 TO ADDRESS OF PROGRAM WS-NAME
           IF PP1 NOT = NULL
               DISPLAY "PP1 NOT NULL"
           END-IF
           IF PP1 = PP2
               DISPLAY "SAME PROGRAM"
           END-IF
           CALL PP1
           CALL PP2
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBP"
           GOBACK.
       END PROGRAM SUBP.
