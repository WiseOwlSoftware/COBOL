      *>--- conformance-case
      *> id: RV-15_65_4-10
      *> rules: [RV-15.65.4-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:15.65.4 RV10 (MODULE-NAME function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.65.4 RV10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> TOPMAIN is itself the element that the operating environment
      *> activated: TOP-LEVEL there is its own name. A compiler that
      *> looks among the activating elements only finds none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TOPMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MAIN-NAME PIC X(60).
       PROCEDURE DIVISION.
           MOVE FUNCTION MODULE-NAME (CURRENT) TO WS-MAIN-NAME
           IF FUNCTION MODULE-NAME (TOP-LEVEL) = WS-MAIN-NAME
               DISPLAY "MAIN IS TOP-LEVEL"
           ELSE
               DISPLAY "MAIN IS NOT TOP-LEVEL"
           END-IF
           CALL "TOPSUB" USING WS-MAIN-NAME
           STOP RUN.
       END PROGRAM TOPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TOPSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TOP-NAME PIC X(60).
       01 WS-CUR-NAME PIC X(60).
       LINKAGE SECTION.
       01 LS-MAIN-NAME PIC X(60).
       PROCEDURE DIVISION USING LS-MAIN-NAME.
           MOVE FUNCTION MODULE-NAME (TOP-LEVEL) TO WS-TOP-NAME
           MOVE FUNCTION MODULE-NAME (CURRENT) TO WS-CUR-NAME
           IF WS-TOP-NAME = LS-MAIN-NAME
               DISPLAY "TOP-LEVEL IS MAIN"
           ELSE
               DISPLAY "TOP-LEVEL IS NOT MAIN"
           END-IF
           IF WS-TOP-NAME = WS-CUR-NAME
               DISPLAY "TOP-LEVEL IS SUB"
           ELSE
               DISPLAY "TOP-LEVEL IS NOT SUB"
           END-IF
           GOBACK.
       END PROGRAM TOPSUB.
