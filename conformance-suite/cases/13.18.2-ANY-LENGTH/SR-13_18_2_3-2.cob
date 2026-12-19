      *>--- conformance-case
      *> id: SR-13_18_2_3-2
      *> rules: [SR-13.18.2.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.2.3 SR2 (ANY LENGTH clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "INNER" USING WS-A
           CALL "INNER" USING WS-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(3).
       01  WS-LEN-E PIC ZZ9.
       LINKAGE SECTION.
       01 LK-ITEM PIC X ANY LENGTH.
       PROCEDURE DIVISION USING LK-ITEM.
           MOVE FUNCTION LENGTH(LK-ITEM) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E ":" LK-ITEM
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM OUTER.
