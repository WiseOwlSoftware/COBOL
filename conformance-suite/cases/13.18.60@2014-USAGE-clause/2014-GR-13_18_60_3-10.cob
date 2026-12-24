      *>--- conformance-case
      *> id: 2014-GR-13_18_60_3-10
      *> rules: [2014-GR-13.18.60.3-10, 2014-DOC-A.1-197]
      *> accept: [2014]
      *> requires: [2014-A.3-17]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.3 GR10 (USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R4201.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC S9(4) USAGE PACKED-DECIMAL VALUE -1234.
          05 P PIC S9(4) USAGE PACKED-DECIMAL VALUE 1234.
          05 U PIC 9(4) USAGE PACKED-DECIMAL VALUE 1234.
       01 X PIC X(9).
       01 E PIC ZZ9.
       01 I PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE G TO X
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 8
               MOVE FUNCTION ORD(X(I:1)) TO E
               DISPLAY E " " WITH NO ADVANCING
           END-PERFORM
           MOVE FUNCTION ORD(X(9:1)) TO E
           DISPLAY E
           STOP RUN.
