      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-17-legal
      *> rules: [2002-SR-13.16.58.2-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR17 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGTYP17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 F1 PIC X(3).
       01 PTR-T TYPEDEF USAGE POINTER TO REC-T.
       01 MY-REC TYPE REC-T.
       01 MY-PTR TYPE PTR-T.
       PROCEDURE DIVISION.
           SET MY-PTR TO NULL
           IF MY-PTR = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "NOT NULL"
           END-IF
           SET MY-PTR TO ADDRESS OF MY-REC
           IF MY-PTR = ADDRESS OF MY-REC
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           MOVE "ABC" TO F1 OF MY-REC
           DISPLAY F1 OF MY-REC
           STOP RUN.
