      *>--- conformance-case
      *> id: 2002-SR-9_3_9-p5
      *> rules: [2002-SR-9.3.9-p5, 2014-GR-9.3.9-p2, 2014-SR-9.3.9-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.3.9 p5 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ALPHA-CLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-WORD PIC X(5) VALUE "ALPHA".
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS ALPHA-CLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. BETA-CLS INHERITS FROM ALPHA-CLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ALPHA-CLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-WORD PIC X(4) VALUE "BETA".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY SHARED-WORD.
       END METHOD SHOW.
       END FACTORY.
       END CLASS BETA-CLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BETA-CLS.
       PROCEDURE DIVISION.
           INVOKE BETA-CLS "SHOW"
           STOP RUN.
       END PROGRAM MAINPROG.
