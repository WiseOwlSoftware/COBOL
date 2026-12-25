*>--- conformance-case
*> id: usage_packed_no_sign
*> rules: [GR-13.18.60.4-11, FMT-13.18.60.2]
*> accept: {from: 2023}
*> requires: [A.3-23]
*> source-format: free
*>---
      *> ISO/IEC 1989:2023 USAGE clause §2023:13.18.60.4 GR11 — PACKED-DECIMAL WITH NO SIGN reserves no sign nibble (SR31 forbids
      *> 'S'); the value is always considered zero-or-positive. The byte width shows it: 6 digits of four bits are 3 bytes,
      *> and the signed item of 6 digits needs more than 3 for its sign. The size of an unsigned item without the phrase
      *> is the implementor's, whose representation of the sign it is, and is not displayed. A negative MOVE stores the magnitude (§2023:8.5.1.2).
      *> The two conditions show the value itself: the editing of WS-NOSIGN-E would drop a sign that the item had kept.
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
           IF WS-NOSIGN < 0
               DISPLAY "NEGATIVE"
           ELSE
               DISPLAY "NOT NEGATIVE"
           END-IF
           IF WS-NOSIGN = 150
               DISPLAY "IS 150"
           ELSE
               DISPLAY "IS NOT 150"
           END-IF
           MOVE WS-NOSIGN TO WS-NOSIGN-E
           DISPLAY "VAL=" WS-NOSIGN-E
           IF FUNCTION BYTE-LENGTH (WS-SIGNED)
              > FUNCTION BYTE-LENGTH (WS-NOSIGN)
               DISPLAY "THE SIGNED ITEM IS WIDER"
           ELSE
               DISPLAY "THE SIGNED ITEM IS NOT WIDER"
           END-IF
           MOVE FUNCTION BYTE-LENGTH (WS-NOSIGN) TO FN-BYTE-LENGTH-E2
           DISPLAY "BL-NOSIGN=" FN-BYTE-LENGTH-E2
           MOVE FUNCTION BYTE-LENGTH (WS-NOSIGN2) TO FN-BYTE-LENGTH-E2
           DISPLAY "BL-NOSIGN2=" FN-BYTE-LENGTH-E2
           STOP RUN.
