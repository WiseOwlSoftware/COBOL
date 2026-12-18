      *>--- conformance-case
      *> id: 2002-RV-15_69-p2-legal
      *> rules: [2002-RV-15.69-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.69 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-MM     PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CURRENT-DATE (5:2) TO W-MM
           IF W-MM >= "01" AND W-MM <= "12"
               DISPLAY "CURRENT-DATE MONTH OK"
           ELSE
               DISPLAY "CURRENT-DATE MONTH BAD"
           END-IF
           MOVE FUNCTION WHEN-COMPILED (5:2) TO W-MM
           IF W-MM >= "01" AND W-MM <= "12"
               DISPLAY "WHEN-COMPILED MONTH OK"
           ELSE
               DISPLAY "WHEN-COMPILED MONTH BAD"
           END-IF
           STOP RUN.
