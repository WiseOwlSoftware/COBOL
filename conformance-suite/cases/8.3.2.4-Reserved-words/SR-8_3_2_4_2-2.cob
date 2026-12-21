      *>--- conformance-case
      *> id: SR-8_3_2_4_2-2
      *> rules: [SR-8.3.2.4.2-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.2.4.2 SR2 (Reserved words). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPCHARS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 7.
       01 B PIC 9(4) VALUE 2.
       01 R PIC 9(6) VALUE 0.
       01 D PIC X(4) VALUE "AB" & "CD".
       01  R-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
       REPLACE ==XVAL== BY ==A==.
           COMPUTE R = (A + B) * B ** 3 - A / 7 *> 9*8-1
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = - R + 100
           MOVE R TO R-E
           DISPLAY R-E
           DISPLAY D
           IF A > B AND B < A AND A >= 7 AND B <= 2
              AND A <> B AND A = 7
               DISPLAY "REL OK"
           ELSE
               DISPLAY "REL BAD"
           END-IF
           DISPLAY XVAL
       REPLACE OFF.
           STOP RUN.
