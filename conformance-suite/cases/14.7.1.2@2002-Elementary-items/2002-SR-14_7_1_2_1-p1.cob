      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-p1
      *> rules: [2002-SR-14.7.1.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 p1 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Formal parameter and argument are both universal object
      *> references, as the rule allows. But REPOSITORY names SUBPRG
      *> before any definition of it, so the program must come first; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: an object reference is passed BY REFERENCE
      *> only by the program-prototype CALL (§2002:14.8.4.2 SR11), here
      *> CALL "SUBPRG" AS NESTED of a directly contained program
      *> (SR13); the activating program is the first program
      *> definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET WS-REF TO NULL
           CALL "SUBPRG" AS NESTED USING BY REFERENCE WS-REF
           IF WS-REF = NULL
               DISPLAY "MAIN STILL NULL"
           ELSE
               DISPLAY "MAIN NOT NULL"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-REF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING BY REFERENCE LS-REF.
           IF LS-REF = NULL
               DISPLAY "SUB GOT NULL"
           ELSE
               DISPLAY "SUB GOT OBJECT"
           END-IF
           GOBACK.
       END PROGRAM SUBPRG.
       END PROGRAM MAINPRG.
