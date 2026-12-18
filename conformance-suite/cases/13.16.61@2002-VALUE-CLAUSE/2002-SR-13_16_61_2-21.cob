      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-21
      *> rules: [2002-SR-13.16.61.2-21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR21 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLAGS PIC 1(3) VALUE B"101".
           88  FLAG-A VALUE B"101" B"111".
           88  FLAG-B VALUE B"000".
       PROCEDURE DIVISION.
           IF FLAG-A
               DISPLAY "A1 TRUE"
           ELSE
               DISPLAY "A1 FALSE"
           END-IF
           SET FLAG-B TO TRUE
           IF FLAG-A
               DISPLAY "A2 TRUE"
           ELSE
               DISPLAY "A2 FALSE"
           END-IF
           IF FLAG-B
               DISPLAY "B TRUE"
           ELSE
               DISPLAY "B FALSE"
           END-IF
           MOVE B"111" TO FLAGS
           IF FLAG-A
               DISPLAY "A3 TRUE"
           ELSE
               DISPLAY "A3 FALSE"
           END-IF
           MOVE B"110" TO FLAGS
           IF FLAG-A
               DISPLAY "A4 TRUE"
           ELSE
               DISPLAY "A4 FALSE"
           END-IF
           STOP RUN.
