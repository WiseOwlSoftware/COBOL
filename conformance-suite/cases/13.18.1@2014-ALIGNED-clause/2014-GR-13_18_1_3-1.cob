      *>--- conformance-case
      *> id: 2014-GR-13_18_1_3-1
      *> rules: [2014-GR-13.18.1.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.1.3 GR1 (ALIGNED clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGGR1.
      * 2014 13.18.1.3 GR1: an ALIGNED bit group starts at the first
      * available byte: after 1 bit the next byte (R, 2 bytes), after 8
      * bits the byte that follows, with none skipped (S, 2 bytes).
      * Without ALIGNED it continues the byte (P, 1 byte; 8.5.1.5.3).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 F PIC 1 USAGE BIT.
          05 BG GROUP-USAGE BIT ALIGNED.
             10 B1 PIC 1(2).
       01 R-IMG REDEFINES R PIC 1(16) USAGE BIT.
       01 S.
          05 F8 PIC 1(8) USAGE BIT.
          05 SG GROUP-USAGE BIT ALIGNED.
             10 S1 PIC 1(2).
       01 S-IMG REDEFINES S PIC 1(16) USAGE BIT.
       01 P.
          05 G PIC 1 USAGE BIT.
          05 PG GROUP-USAGE BIT.
             10 P1 PIC 1(2).
       PROCEDURE DIVISION.
           MOVE B"0000000000000000" TO R-IMG
           MOVE B"0000000000000000" TO S-IMG
           MOVE B"1" TO F
           MOVE B"11" TO B1
           MOVE B"10000001" TO F8
           MOVE B"11" TO S1
           IF FUNCTION BYTE-LENGTH (R) = 2
               DISPLAY "ALIGNED GROUP 2 BYTES"
           ELSE
               DISPLAY "ALIGNED GROUP NOT 2 BYTES"
           END-IF
           DISPLAY "R=" R-IMG
           IF FUNCTION BYTE-LENGTH (S) = 2
               DISPLAY "NO BYTE SKIPPED"
           ELSE
               DISPLAY "BYTE SKIPPED"
           END-IF
           DISPLAY "S=" S-IMG
           IF FUNCTION BYTE-LENGTH (P) = 1
               DISPLAY "PLAIN GROUP 1 BYTE"
           ELSE
               DISPLAY "PLAIN GROUP NOT 1 BYTE"
           END-IF
           STOP RUN.
