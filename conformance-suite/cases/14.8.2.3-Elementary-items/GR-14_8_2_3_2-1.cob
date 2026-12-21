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
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.4.3 SR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "MIDPROG"
           STOP RUN.
       END PROGRAM MAINPROG.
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
           GOBACK.
       END PROGRAM SUBPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           CALL SUBPROG USING BY REFERENCE OBJ
           IF OBJ = NULL
               DISPLAY "OBJ STILL NULL"
           ELSE
               DISPLAY "OBJ NOT NULL"
           END-IF
           GOBACK.
       END PROGRAM MIDPROG.
