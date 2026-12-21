      *>--- conformance-case
      *> id: SR-12_3_8_3-5
      *> rules: [SR-12.3.8.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.8.3 SR5 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.3.8.3 SR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. Greet AS "Greet".
       PROCEDURE DIVISION.
           DISPLAY "GREET-START"
           INVOKE Counter "Hello"
           DISPLAY "GREET-END"
           GOBACK.
       END METHOD Greet.
       METHOD-ID. Hello AS "Hello".
       PROCEDURE DIVISION.
           DISPLAY "HELLO"
           GOBACK.
       END METHOD Hello.
       END FACTORY.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter.
       PROCEDURE DIVISION.
           INVOKE Counter "Greet"
           STOP RUN.
       END PROGRAM MAINPROG.
