*>--- conformance-case
*> id: usage_packed_no_sign
*> rules: [GR-13.18.60.4-11, FMT-13.18.60.2]
*> accept: {from: 2023}
*> requires: [A.3-23]
*> source-format: free
*>---
      *> ISO/IEC 1989:2023 USAGE clause §2023:13.18.60.4 GR11 — PACKED-DECIMAL WITH NO SIGN reserves no sign nibble (SR31 forbids
      *> 'S'); the value is always considered zero-or-positive. The ONLY observable difference from plain unsigned
      *> packed is the byte width: NO SIGN = ceil(Digits/2); plain packed = Digits/2+1 (still a sign nibble). The
      *> delta shows only for EVEN digit counts — 9(6): 3 vs 4. A negative MOVE stores the magnitude (§2023:8.5.1.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSIGN23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PLAIN   PIC 9(6) PACKED-DECIMAL.
       01 WS-NOSIGN  PIC 9(6) PACKED-DECIMAL WITH NO SIGN.
       01 WS-NOSIGN2 PIC 9(6) PACKED-DECIMAL NO SIGN.
01  WS-NOSIGN-E PIC ZZZZZ9.
01  FN-BYTE-LENGTH-E1 PIC ZZZZZZZZ9.
01  FN-BYTE-LENGTH-E2 PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -150 TO WS-NOSIGN
           MOVE WS-NOSIGN TO WS-NOSIGN-E
           DISPLAY "VAL=" WS-NOSIGN-E
           MOVE FUNCTION BYTE-LENGTH (WS-PLAIN) TO FN-BYTE-LENGTH-E1
           DISPLAY "BL-PLAIN=" FN-BYTE-LENGTH-E1
           MOVE FUNCTION BYTE-LENGTH (WS-NOSIGN) TO FN-BYTE-LENGTH-E2
           DISPLAY "BL-NOSIGN=" FN-BYTE-LENGTH-E2
           MOVE FUNCTION BYTE-LENGTH (WS-NOSIGN2) TO FN-BYTE-LENGTH-E2
           DISPLAY "BL-NOSIGN2=" FN-BYTE-LENGTH-E2
           STOP RUN.
