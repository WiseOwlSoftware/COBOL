      *>--- conformance-case
      *> id: GR-8_4_3_12_4-3
      *> rules: [GR-8.4.3.12.4-3, 2014-GR-8.4.2.12.3-3, GR-8.5.2.7-p1,
      *>    2014-GR-8.5.2.6-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.12.4 GR3 (Function-address-identifier). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLE-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END FUNCTION DOUBLE-IT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLE-IT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP1 USAGE FUNCTION-POINTER TO DOUBLE-IT.
       01 FP2 USAGE FUNCTION-POINTER TO DOUBLE-IT.
       01 X PIC 9(4) VALUE 21.
       01 Y PIC 9(4).
       01  Y-E PIC ZZZ9.
       PROCEDURE DIVISION.
           SET FP1 TO ADDRESS OF FUNCTION DOUBLE-IT
           SET FP2 TO FP1
           IF FP1 NOT = NULL
               DISPLAY "NOT NULL"
           ELSE
               DISPLAY "NULL"
           END-IF
           IF FP1 = FP2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           MOVE FUNCTION DOUBLE-IT (X) TO Y
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
       END PROGRAM MAINP.
