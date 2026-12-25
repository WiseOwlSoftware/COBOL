      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_1-p2
      *> rules: [2002-GR-9.3.7.1.1-p2, 2014-GR-9.3.8.1.1-p2,
      *>    2014-GR-10.3-p1, 2002-GR-10.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1.1 p2 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. GREETER.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-TEXT PIC X(5).
       PROCEDURE DIVISION RETURNING LS-TEXT.
       END METHOD GREET.
       END INTERFACE GREETER.

       IDENTIFICATION DIVISION.
       CLASS-ID. HELLO INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE GREETER.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS GREETER.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-TEXT PIC X(5).
       PROCEDURE DIVISION RETURNING LS-TEXT.
           MOVE "HELLO" TO LS-TEXT.
       END METHOD GREET.
       END OBJECT.
       END CLASS HELLO.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS HELLO
           INTERFACE GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE OBJECT REFERENCE GREETER.
       01 WS-TEXT PIC X(5).
       PROCEDURE DIVISION.
           INVOKE HELLO "NEW" RETURNING G.
           INVOKE G "GREET" RETURNING WS-TEXT.
           DISPLAY WS-TEXT.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM MAINPROG.
