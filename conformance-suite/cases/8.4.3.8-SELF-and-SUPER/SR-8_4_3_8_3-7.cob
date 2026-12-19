      *>--- conformance-case
      *> id: SR-8_4_3_8_3-7
      *> rules: [SR-8.4.3.8.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.8.3 SR7 (SELF and SUPER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.4.3.8.3 SR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAY.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "HELLO" TO R.
           GOBACK.
       END METHOD SAY.
       IDENTIFICATION DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF GREETER.
       01 W PIC X(5).
       PROCEDURE DIVISION.
           SET F TO SELF.
           INVOKE F "SAY" RETURNING W.
           DISPLAY "TYPED:" W.
           GOBACK.
       END METHOD RUNIT.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "RUNIT".
           STOP RUN.
       END PROGRAM MAINPROG.
