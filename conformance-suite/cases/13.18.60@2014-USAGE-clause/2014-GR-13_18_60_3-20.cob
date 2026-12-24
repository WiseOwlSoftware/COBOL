      *>--- conformance-case
      *> id: 2014-GR-13_18_60_3-20
      *> rules: [2014-GR-13.18.60.3-20]
      *> accept: [2014]
      *> requires: [2014-A.3-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.3 GR20 (USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GS.
          05 GS-X0 PIC X.
          05 GS-B0 USAGE BINARY-CHAR SIGNED.
          05 GS-X1 PIC X.
          05 GS-B1 USAGE BINARY-SHORT SIGNED.
          05 GS-X2 PIC X.
          05 GS-B2 USAGE BINARY-LONG SIGNED.
          05 GS-X3 PIC X.
          05 GS-B3 USAGE BINARY-DOUBLE SIGNED.
       01 GU.
          05 GU-X0 PIC X.
          05 GU-B0 USAGE BINARY-CHAR UNSIGNED.
          05 GU-X1 PIC X.
          05 GU-B1 USAGE BINARY-SHORT UNSIGNED.
          05 GU-X2 PIC X.
          05 GU-B2 USAGE BINARY-LONG UNSIGNED.
          05 GU-X3 PIC X.
          05 GU-B3 USAGE BINARY-DOUBLE UNSIGNED.
       01 S-E PIC ZZ9.
       01 U-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION BYTE-LENGTH(GS) TO S-E
           MOVE FUNCTION BYTE-LENGTH(GU) TO U-E
           DISPLAY "SIGNED=" S-E " UNSIGNED=" U-E
           STOP RUN.
