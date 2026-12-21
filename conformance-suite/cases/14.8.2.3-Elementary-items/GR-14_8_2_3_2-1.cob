      *>--- conformance-case
      *> id: GR-14_8_2_3_2-1
      *> rules: [GR-14.8.2.3.2-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.3.2 GR1 (Elementary items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           CALL "SUBPROG" USING OBJ
           IF OBJ = NULL
               DISPLAY "OBJ STILL NULL"
           ELSE
               DISPLAY "OBJ NOT NULL"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING P.
           IF P = NULL
               DISPLAY "P IS NULL"
           ELSE
               DISPLAY "P NOT NULL"
           END-IF
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
