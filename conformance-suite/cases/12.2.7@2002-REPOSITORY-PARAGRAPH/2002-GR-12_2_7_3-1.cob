      *>--- conformance-case
      *> id: 2002-GR-12_2_7_3-1
      *> rules: [2002-GR-12.2.7.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.7.3 GR1 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MYCLS.
       END CLASS MYCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ1 USAGE OBJECT REFERENCE MYCLS.
       PROCEDURE DIVISION.
           SET OBJ1 TO NULL
           IF OBJ1 = NULL
               DISPLAY "OUTER NULL"
           ELSE
               DISPLAY "OUTER NOT NULL"
           END-IF
           CALL "INNERPRG"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ2 USAGE OBJECT REFERENCE MYCLS.
       PROCEDURE DIVISION.
           SET OBJ2 TO NULL
           IF OBJ2 = NULL
               DISPLAY "INNER NULL"
           ELSE
               DISPLAY "INNER NOT NULL"
           END-IF
           EXIT PROGRAM.
       END PROGRAM INNERPRG.
       END PROGRAM MAINPRG.
