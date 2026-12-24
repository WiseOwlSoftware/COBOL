*>--- conformance-case
*> id: intrinsics_byte_length
*> rules: [RV-15.50.4-2, 2002-RV-15.39.3-2]
*> accept: [2002]
*> requires: [2002-B.3-4, 2002-B.3-6]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: every BYTE-LENGTH value is a byte size the implementor chooses: the size of a
*>   DISPLAY character (§2002:13.16.58.3 GR7) and of a national character (GR8), the
*>   representation of COMPUTATIONAL (GR6), PACKED-DECIMAL (GR10) and BINARY-CHAR (GR13).
      *> FUNCTION BYTE-LENGTH counts bytes (§2002:15.12.3 RV1, "the length of argument-1 in
      *> number of bytes"); FUNCTION LENGTH counts character positions (§2002:15.39.3 RV2,
      *> national character positions for a national item). Only LEN-N=03 is fixed by the
      *> standard. The other lines are WiseOwl COBOL's sizes: DISPLAY 1 byte per position,
      *> NATIONAL 2 bytes per position (UTF-16), BINARY S9(4) 2 bytes, PACKED-DECIMAL S9(5)
      *> digits/2+1 = 3 bytes, BINARY-CHAR 1 byte; the group is 3 + 2*2 = 7 bytes. Each
      *> integer result is moved to an unsigned DISPLAY item before DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11BYTELEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X    PIC X(5).
       01 WS-N    PIC N(3).
       01 WS-COMP PIC S9(4) USAGE COMP.
       01 WS-PACK PIC S9(5) USAGE PACKED-DECIMAL.
       01 WS-BC   USAGE BINARY-CHAR.
       01 WS-GRP.
          05 WS-G-A PIC X(3).
          05 WS-G-N PIC N(2).
       01 WS-R    PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION BYTE-LENGTH(WS-X) TO WS-R
           DISPLAY "BL-X=" WS-R
           MOVE FUNCTION BYTE-LENGTH(WS-N) TO WS-R
           DISPLAY "BL-N=" WS-R
           MOVE FUNCTION LENGTH(WS-N) TO WS-R
           DISPLAY "LEN-N=" WS-R
           MOVE FUNCTION BYTE-LENGTH(WS-COMP) TO WS-R
           DISPLAY "BL-COMP=" WS-R
           MOVE FUNCTION BYTE-LENGTH(WS-PACK) TO WS-R
           DISPLAY "BL-PACK=" WS-R
           MOVE FUNCTION BYTE-LENGTH(WS-BC) TO WS-R
           DISPLAY "BL-BC=" WS-R
           MOVE FUNCTION BYTE-LENGTH(WS-GRP) TO WS-R
           DISPLAY "BL-GRP=" WS-R
           MOVE FUNCTION BYTE-LENGTH("ABCDE") TO WS-R
           DISPLAY "BL-LIT=" WS-R
           STOP RUN.
