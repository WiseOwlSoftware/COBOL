      *>--- conformance-case
      *> id: 2002-SR-14_4_2_1-p1
      *> rules: [2002-SR-14.4.2.1-p1, 2014-SR-14.5.2.1-p1,
      *>    GR-14.5.1-p4, SR-14.5.3.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.4.2.1 p1 (Scope of statements). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCOPET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       01 Y PIC 9 VALUE 1.
       01  X-E PIC X.
       PROCEDURE DIVISION.
           ADD 5 TO X
               ON SIZE ERROR
                   IF Y = 1
                       DISPLAY "OVERFLOW"
                   ELSE
                       DISPLAY "OTHER"
                   END-IF
                   DISPLAY "AFTER IF"
               NOT ON SIZE ERROR
                   DISPLAY "NO OVERFLOW"
           END-ADD
           MOVE X TO X-E
           DISPLAY "X=" X-E
           STOP RUN.
