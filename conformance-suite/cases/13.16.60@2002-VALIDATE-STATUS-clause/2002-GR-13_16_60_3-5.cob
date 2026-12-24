      *>--- conformance-case
      *> id: 2002-GR-13_16_60_3-5
      *> rules: [2002-GR-13.16.60.3-5, 2014-GR-13.18.62.3-5]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.3 GR5 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-REC.
           05  IN-NUM          PIC 9(3).
       01  STAT-1              PIC X
           VALIDATE-STATUS IS "A" WHEN ERROR FOR IN-NUM
           VALIDATE-STATUS IS "B" WHEN ERROR FOR IN-NUM
           VALIDATE-STATUS IS "C" WHEN NO ERROR FOR IN-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACE TO STAT-1
           MOVE "ABC" TO IN-REC
           VALIDATE IN-REC
           DISPLAY "BAD:" STAT-1
           MOVE SPACE TO STAT-1
           MOVE "123" TO IN-REC
           VALIDATE IN-REC
           DISPLAY "GOOD:" STAT-1
           STOP RUN.
