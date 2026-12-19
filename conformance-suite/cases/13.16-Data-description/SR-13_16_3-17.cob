      *>--- conformance-case
      *> id: SR-13_16_3-17
      *> rules: [SR-13.16.3-17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR17 (Data description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-A
           CALL "SUBP" USING WS-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(2).
       01  WS-LEN-E PIC Z9.
       LINKAGE SECTION.
       01 LK-ITEM PIC X ANY LENGTH USAGE DISPLAY.
       PROCEDURE DIVISION USING LK-ITEM.
           MOVE FUNCTION LENGTH(LK-ITEM) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY LK-ITEM
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
