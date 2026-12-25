      *>--- conformance-case
      *> id: GR-8_4_3_13_4-3
      *> rules: [GR-8.4.3.13.4-3, GR-8.5.2.15-p1, GR-8.4.3.13.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.13.4 GR3 (Program-address-identifier). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text,
      *> §2023:8.4.3.13.4 GR3) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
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
       01 PP-T TYPEDEF USAGE PROGRAM-POINTER TO SUBP-PROTO.
       01 PP TYPE PP-T.
       PROCEDURE DIVISION.
           SET PP TO NULL
           SET PP TO ADDRESS OF PROGRAM SUBP-PROTO
           IF PP = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
               CALL PP
           END-IF
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP AS "SUBP".
       PROCEDURE DIVISION.
           DISPLAY "IN SUBP"
           GOBACK.
       END PROGRAM SUBP.
