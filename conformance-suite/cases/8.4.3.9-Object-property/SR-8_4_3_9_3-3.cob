      *>--- conformance-case
      *> id: SR-8_4_3_9_3-3
      *> rules: [SR-8.4.3.9.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.3 SR3 (Object property). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.9.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY Val.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-VAL PIC 9(3).
       PROCEDURE DIVISION RETURNING LS-VAL.
           MOVE 42 TO LS-VAL
           GOBACK.
       END METHOD.
       END FACTORY.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY Val.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3).
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE Val OF Counter TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           ADD 1 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       END PROGRAM MAINPROG.
