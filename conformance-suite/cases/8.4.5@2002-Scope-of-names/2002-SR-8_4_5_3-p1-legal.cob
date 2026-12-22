      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p1-legal
      *> rules: [2002-SR-8.4.5.3-p1, SR-8.4.6.4-p1, SR-8.4.6.4-p5]
      *> accept: [2002, 2023]
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.3 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. THING.
       END CLASS THING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS THING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-A USAGE OBJECT REFERENCE THING.
       PROCEDURE DIVISION.
           SET OBJ-A TO NULL
           IF OBJ-A = NULL
               DISPLAY "OUTER NULL"
           ELSE
               DISPLAY "OUTER NOT NULL"
           END-IF
           CALL "INNERP"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-B USAGE OBJECT REFERENCE THING.
       PROCEDURE DIVISION.
           SET OBJ-B TO NULL
           IF OBJ-B = NULL
               DISPLAY "INNER NULL"
           ELSE
               DISPLAY "INNER NOT NULL"
           END-IF
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
