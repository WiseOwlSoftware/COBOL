      *>--- conformance-case
      *> id: 2002-SR-8_4_2_10_2-1
      *> rules: [2002-SR-8.4.2.10.2-1, 2014-SR-8.4.2.10.2-1,
      *>    2014-GR-8.4.2.10-p1, 2002-GR-8.4.2.10-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.10.2 SR1 (Predefined-address). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF X
           IF P = NULL
               DISPLAY "NULL1"
           ELSE
               DISPLAY "NOTNULL1"
           END-IF
           SET P TO NULL
           IF P = NULL
               DISPLAY "NULL2"
           ELSE
               DISPLAY "NOTNULL2"
           END-IF
           IF NULL = P
               DISPLAY "NULL3"
           ELSE
               DISPLAY "NOTNULL3"
           END-IF
           STOP RUN.
