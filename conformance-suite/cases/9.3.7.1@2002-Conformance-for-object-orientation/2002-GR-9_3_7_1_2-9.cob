      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-9
      *> rules: [2002-GR-9.3.7.1.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR9 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCPT.
       END CLASS EXCPT.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IGREET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCPT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION RAISING EXCPT.
       END METHOD GREET.
       END INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       CLASS-ID. CGREET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCPT
           INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION RAISING EXCPT.
           DISPLAY "HELLO FROM GREET".
       END METHOD GREET.
       END FACTORY.
       END CLASS CGREET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CGREET.
       PROCEDURE DIVISION.
           DISPLAY "START".
           INVOKE CGREET "GREET".
           DISPLAY "END".
           STOP RUN.
       END PROGRAM MAINPROG.
