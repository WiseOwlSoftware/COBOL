      *>--- conformance-case
      *> id: SR-14_9_39_3-10
      *> rules: [SR-14.9.39.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR10 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.39.3 SR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. Greeter.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Greet.
       PROCEDURE DIVISION.
       END METHOD Greet.
       END INTERFACE Greeter.
       IDENTIFICATION DIVISION.
       CLASS-ID. Hello.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE Greeter.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS Greeter.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Greet.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD Greet.
       END OBJECT.
       END CLASS Hello.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Hello
           INTERFACE Greeter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-REF USAGE OBJECT REFERENCE Greeter.
       01 H-REF USAGE OBJECT REFERENCE Hello.
       PROCEDURE DIVISION.
           SET H-REF TO NULL
           SET G-REF TO H-REF
           IF G-REF = NULL
               DISPLAY "B NULL"
           ELSE
               DISPLAY "B NOT NULL"
           END-IF
           SET G-REF TO NULL
           IF G-REF = NULL
               DISPLAY "E NULL"
           ELSE
               DISPLAY "E NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM MAINPROG.
