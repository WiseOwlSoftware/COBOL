      *>--- conformance-case
      *> id: GR-14_8_2_3_2-3
      *> rules: [GR-14.8.2.3.2-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.3.2 GR3 (Elementary items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.4.3 SR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PT.
       END CLASS PT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "MIDP"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE PT.
       PROCEDURE DIVISION USING R.
           IF R = NULL
               DISPLAY "SUB NULL"
           ELSE
               DISPLAY "SUB SET"
           END-IF
           GOBACK.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PT
           PROGRAM SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PT.
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           CALL SUBP USING BY REFERENCE OBJ
           IF OBJ = NULL
               DISPLAY "MAIN NULL"
           ELSE
               DISPLAY "MAIN SET"
           END-IF
           GOBACK.
       END PROGRAM MIDP.
