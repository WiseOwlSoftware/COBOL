*>--- conformance-case
*> id: dynamic_length_limit
*> rules: [GR-13.18.19.4-2, GR-14.9.25.4-8, 2014-GR-8.5.1.7-p2,
*>    2014-GR-8.5.1.7.3-p3, 2014-GR-8.6.3-p12, 2014-DOC-A.4.4-1,
*>    2014-GR-13.18.19.3-2, 2014-GR-14.9.24.3-8, GR-8.5.1.10.1-p2,
*>    GR-8.5.1.10.4-p3]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*>---
      *> DYNAMIC LENGTH LIMIT (ISO 13.18.19.4 GR2 / 8.5.1.10.4): a receiving
      *> MOVE truncates on the RIGHT to the LIMIT with no padding. Also the
      *> VALUE initial length (8.6.4 — a VALUE clause defines the initial
      *> length) and a value below the LIMIT, which is stored whole. An item
      *> without a LIMIT phrase has the implementor's maximum.
      *> GR2 counts characters, so a national item with a LIMIT of 5 keeps
      *> five national characters; a limit taken as bytes keeps fewer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-LENGTH-LIMIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-L  PIC X DYNAMIC LENGTH LIMIT IS 5.
       01 WS-U  PIC X DYNAMIC LENGTH LIMIT IS 40 VALUE "SEED".
       01 WS-NL PIC N DYNAMIC LENGTH LIMIT IS 5.
       01 WS-N  PIC 9(2).
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGHIJ" TO WS-L.
           DISPLAY "L[" WS-L "]".
           MOVE FUNCTION LENGTH(WS-L) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "LLEN=" WS-N-E.
           DISPLAY "U[" WS-U "]".
           MOVE FUNCTION LENGTH(WS-U) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "ULEN=" WS-N-E.
           MOVE "A VERY LONG UNBOUNDED STRING VALUE" TO WS-U.
           DISPLAY "U2[" WS-U "]".
           MOVE FUNCTION LENGTH(WS-U) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "U2LEN=" WS-N-E.
           MOVE N"ABCDEFG" TO WS-NL.
           IF WS-NL = N"ABCDE"
               DISPLAY "FIVE NATIONAL CHARACTERS"
           ELSE
               DISPLAY "NATIONAL LIMIT WRONG"
           END-IF.
           STOP RUN.
