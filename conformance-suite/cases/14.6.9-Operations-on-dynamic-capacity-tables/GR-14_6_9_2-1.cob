      *>--- conformance-case
      *> id: GR-14_6_9_2-1
      *> rules: [GR-14.6.9.2-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.9.2 GR1 (Operations on dynamic-capacity tables). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SG.
          05 ST PIC X OCCURS DYNAMIC CAPACITY IN SCAP
                FROM 1 TO 5.
       01 RG.
          05 RT PIC X OCCURS DYNAMIC CAPACITY IN RCAP
                FROM 1 TO 2.
       01 N PIC 9.
       PROCEDURE DIVISION.
           MOVE "A" TO ST(1)
           MOVE "B" TO ST(2)
           MOVE "C" TO ST(3)
           MOVE "Y" TO RT(1)
           MOVE "Z" TO RT(2)
           MOVE ST TO RT
           MOVE RCAP TO N
           DISPLAY N
           DISPLAY RT(1) RT(2)
           IF FUNCTION EXCEPTION-STATUS = SPACES
              DISPLAY "NO EXCEPTION"
           ELSE
              DISPLAY "EXCEPTION"
           END-IF
           STOP RUN.
