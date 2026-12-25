      *>--- conformance-case
      *> id: 2002-GR-9_3_9-p1
      *> rules: [2002-GR-9.3.9-p1, 2014-GR-9.3.8.1.1-p1,
      *>    2014-GR-9.3.9-p1, 2002-GR-13.16.61.3-4, 2002-FMT-14.1.1,
      *>    2002-GR-9.3.7.1.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.3.9 p1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. SUPERC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "SUPER GREET"
           DISPLAY MSG.
       END METHOD GREET.
       END OBJECT.
       END CLASS SUPERC.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUBC INHERITS FROM SUPERC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUPERC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS SUBC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE SUBC.
       PROCEDURE DIVISION.
           INVOKE SUBC "New" RETURNING OBJ
           INVOKE OBJ "GREET"
           STOP RUN.
       END PROGRAM MAINP.
