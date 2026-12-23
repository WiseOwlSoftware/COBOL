      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-9-legal
      *> rules: [2002-SR-13.16.43.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR9 (RENAMES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 B1 PIC 1(4) USAGE BIT VALUE B"1010".
          05 B2 PIC 1(4) USAGE BIT VALUE B"0101".
       66 R1 RENAMES B1 THRU B2.
       01 REC2.
          05 C1 PIC 1(4) USAGE BIT VALUE B"1010".
          05 C2 PIC 1(4) USAGE BIT VALUE B"0101".
       66 R2 RENAMES C1 THRU C2.
       PROCEDURE DIVISION.
           IF R1 = R2
               DISPLAY "RENAMED 8 BITS OK"
           ELSE
               DISPLAY "RENAMED 8 BITS BAD"
           END-IF
           MOVE B"0100" TO C2
           IF R1 = R2
               DISPLAY "C2 NOT RENAMED"
           ELSE
               DISPLAY "C2 RENAMED"
           END-IF
           STOP RUN.
