      *>--- conformance-case
      *> id: 2002-SR-11_2_2-9
      *> rules: [2002-SR-11.2.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.2.2 SR9 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Thing.
       END CLASS Thing.
       IDENTIFICATION DIVISION.
       CLASS-ID. Box USING Elem.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Elem.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Hello.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE Elem.
       PROCEDURE DIVISION.
           SET X TO NULL
           IF X = NULL
               DISPLAY "NULL OK"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           DISPLAY "BOX HELLO"
           EXIT METHOD.
       END METHOD Hello.
       END FACTORY.
       END CLASS Box.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Thing
           CLASS Box
           CLASS ThingBox EXPANDS Box USING Thing.
       PROCEDURE DIVISION.
           INVOKE ThingBox "Hello"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPRG.
