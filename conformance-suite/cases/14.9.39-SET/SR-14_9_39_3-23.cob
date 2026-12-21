      *>--- conformance-case
      *> id: SR-14_9_39_3-23
      *> rules: [SR-14.9.39.3-23]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR23 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.39.3 SR23) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM    PIC X(5) VALUE "HELLO".
       01 PTR-A      USAGE POINTER.
       01 PTR-B      USAGE POINTER.
       01 PTR-C      USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PTR-A TO ADDRESS OF WS-ITEM
           SET PTR-B TO PTR-A
           IF PTR-B = PTR-A
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           SET PTR-C TO NULL
           SET PTR-B TO PTR-C
           IF PTR-B = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
