*>--- conformance-case
*> id: usage_packed_no_sign
*> rules: [GR-13.18.60.4-11, FMT-13.18.60.2]
*> accept: {from: 2023}
*> requires: [A.3-23]
*> source-format: free
*>---
      *> ISO/IEC 1989:2023 USAGE clause §2023:13.18.60.4 GR11 — PACKED-DECIMAL WITH NO SIGN reserves no sign nibble (SR31 forbids
      *> 'S'); the value is always considered zero-or-positive. Two digits stand in a
      *> byte, so the six digits of the NO SIGN item take 3 bytes, and the item PIC S9(6) has storage for its sign beside
      *> them, so it is longer. How an unsigned item without the phrase represents its sign is the implementor's, so its
      *> size is not asked. A negative MOVE stores the magnitude (§2023:8.5.1.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSIGN23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SIGNED  PIC S9(6) PACKED-DECIMAL.
       01 WS-NOSIGN  PIC 9(6) PACKED-DECIMAL WITH NO SIGN.
       01 WS-NOSIGN2 PIC 9(6) PACKED-DECIMAL NO SIGN.
01  WS-NOSIGN-E PIC ZZZZZ9.
01  FN-BYTE-LENGTH-E2 PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -150 TO WS-NOSIGN
           MOVE WS-NOSIGN TO WS-NOSIGN-E
           DISPLAY "VAL=" WS-NOSIGN-E
           IF FUNCTION BYTE-LENGTH (WS-NOSIGN)
              < FUNCTION BYTE-LENGTH (WS-SIGNED)
               DISPLAY "SHORTER THAN WITH A SIGN"
           ELSE
               DISPLAY "NOT SHORTER THAN WITH A SIGN"
           END-IF
           MOVE FUNCTION BYTE-LENGTH (WS-NOSIGN) TO FN-BYTE-LENGTH-E2
           DISPLAY "BL-NOSIGN=" FN-BYTE-LENGTH-E2
           MOVE FUNCTION BYTE-LENGTH (WS-NOSIGN2) TO FN-BYTE-LENGTH-E2
           DISPLAY "BL-NOSIGN2=" FN-BYTE-LENGTH-E2
           STOP RUN.
