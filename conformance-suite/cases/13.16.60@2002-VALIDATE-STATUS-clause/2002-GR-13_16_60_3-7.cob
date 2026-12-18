      *>--- conformance-case
      *> id: 2002-GR-13_16_60_3-7
      *> rules: [2002-GR-13.16.60.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.60.3 GR7 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG PIC X.
       01 REC.
          05 FLD-A PIC 9(3) PRESENT WHEN FLAG = "Y".
          05 FLD-B PIC 9(3).
       01 STAT-A PIC X
          VALIDATE-STATUS IS "E" WHEN ERROR FOR FLD-A
          VALIDATE-STATUS IS "V" WHEN NO ERROR FOR FLD-A.
       01 STAT-B PIC X
          VALIDATE-STATUS IS "E" WHEN ERROR FOR FLD-B
          VALIDATE-STATUS IS "V" WHEN NO ERROR FOR FLD-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "N" TO FLAG
           MOVE "ABC123" TO REC
           MOVE "?" TO STAT-A
           MOVE "?" TO STAT-B
           VALIDATE REC
           IF STAT-A = "E" OR STAT-A = "V"
               DISPLAY "A JUDGED"
           ELSE
               DISPLAY "A NEITHER"
           END-IF
           DISPLAY "B " STAT-B
           STOP RUN.
