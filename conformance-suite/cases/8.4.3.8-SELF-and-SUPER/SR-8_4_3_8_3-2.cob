      *>--- conformance-case
      *> id: SR-8_4_3_8_3-2
      *> rules: [SR-8.4.3.8.3-2, SR-8.4.3.8.3-1, 2014-SR-8.4.2.8.2-1,
      *>    2002-SR-8.4.2.8.2-1, 2002-GR-9.3.5-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.8.3 SR2 (SELF and SUPER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.8.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DEMO.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAYIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 OBJREF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OBJREF TO SELF
           INVOKE OBJREF "HELLO"
           IF OBJREF = SELF
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           GOBACK.
       END METHOD SAYIT.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO"
           GOBACK.
       END METHOD HELLO.
       END FACTORY.
       END CLASS DEMO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DEMO.
       PROCEDURE DIVISION.
           INVOKE DEMO "SAYIT"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
