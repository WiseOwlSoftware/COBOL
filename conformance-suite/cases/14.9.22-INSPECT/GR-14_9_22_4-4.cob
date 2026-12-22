      *>--- conformance-case
      *> id: GR-14_9_22_4-4
      *> rules: [GR-14.9.22.4-4, 2014-GR-14.9.21.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.22.4 GR4 (INSPECT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  PIC 9(5) VALUE 10203.
       01 S  PIC S9(5) VALUE -10203.
       01 E  PIC ZZ9.99.
       01 D  PIC -9(5).
       01 C1 PIC 99 VALUE 0.
       01 C2 PIC 99 VALUE 0.
       01 C3 PIC 99 VALUE 0.
       01  C1-E PIC Z9.
       01  U-E PIC ZZZZ9.
       01  C2-E PIC Z9.
       01  C3-E PIC Z9.
       PROCEDURE DIVISION.
           INSPECT U TALLYING C1 FOR ALL "0"
           INSPECT U REPLACING ALL "0" BY "9"
           MOVE C1 TO C1-E
           DISPLAY C1-E
           MOVE U TO U-E
           DISPLAY U-E
           INSPECT S TALLYING C2 FOR ALL "3"
           INSPECT S REPLACING ALL "0" BY "9"
           MOVE C2 TO C2-E
           DISPLAY C2-E
           MOVE S TO D
           DISPLAY D
           MOVE 1.5 TO E
           INSPECT E TALLYING C3 FOR LEADING SPACE
           INSPECT E REPLACING ALL SPACE BY "*"
           MOVE C3 TO C3-E
           DISPLAY C3-E
           DISPLAY E
           STOP RUN.
