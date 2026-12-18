      *>--- conformance-case
      *> id: 2002-FMT-13_14_1
      *> rules: [2002-FMT-13.14.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.1 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
           05 A PIC X(3) VALUE "ABC".
           05 B PIC X(3) VALUE "DEF".
       66 AB RENAMES A THRU B.
       01 N PIC 9 VALUE 2.
           88 IS-TWO VALUE 2.
       01 W PIC X(4) VALUE "WXYZ".
       01 W2 REDEFINES W PIC X(2).
       01 J PIC X(5) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           DISPLAY AB
           IF IS-TWO
               DISPLAY "TWO"
           END-IF
           DISPLAY W2
           MOVE "AB" TO J
           DISPLAY "[" J "]"
           STOP RUN.
