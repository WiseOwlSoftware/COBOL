      *>--- conformance-case
      *> id: SR-14_9_39_3-24
      *> rules: [SR-14.9.39.3-24, GR-8.5.2.6-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR24 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.39.3 SR24) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-TEXT        TYPEDEF PIC X(5).
       01 PTR-T         TYPEDEF USAGE POINTER TO T-TEXT.
       01 PTR-A         TYPE PTR-T.
       01 PTR-B         TYPE PTR-T.
       01 BASED-ITEM    TYPE T-TEXT BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE BASED-ITEM RETURNING PTR-A
           MOVE "HELLO" TO BASED-ITEM
           SET PTR-B TO PTR-A
           SET PTR-B UP BY 0
           SET ADDRESS OF BASED-ITEM TO PTR-B
           DISPLAY BASED-ITEM
           IF PTR-B = PTR-A
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
