      *>--- conformance-case
      *> id: GR-14_6_9_2-1
      *> rules: [GR-14.6.9.2-1, 2014-GR-8.5.1.6.3.5.1-1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.6.9.2 GR1 (Operations on dynamic-capacity tables). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text,
      *> §2023:14.6.9.2) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SG.
          05 ST PIC X OCCURS DYNAMIC CAPACITY IN SCAP
                FROM 1 TO 5.
       01 RG.
          05 RT PIC X OCCURS 2.
       PROCEDURE DIVISION.
           MOVE "A" TO ST(1)
           MOVE "B" TO ST(2)
           MOVE "C" TO ST(3)
           MOVE "Y" TO RT(1)
           MOVE "Z" TO RT(2)
           MOVE SG TO RG
           DISPLAY "[" RG "]"
           IF FUNCTION EXCEPTION-STATUS = SPACES
              DISPLAY "NO EXCEPTION"
           ELSE
              DISPLAY "EXCEPTION"
           END-IF
           STOP RUN.
