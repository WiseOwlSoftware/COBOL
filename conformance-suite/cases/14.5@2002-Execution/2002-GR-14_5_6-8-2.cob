      *>--- conformance-case
      *> id: 2002-GR-14_5_6-8-2
      *> rules: [2002-GR-14.5.6-8, 2014-GR-14.6.6-8, 2014-GR-8.2-T1.6]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:14.5.6 GR8 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR8DRAFT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US"
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DUS PIC X(40).
       01 DDE PIC X(40).
       01 DCUR PIC X(40).
       01 TUS PIC X(40).
       01 TDE PIC X(40).
       01 TCUR PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-DATE("20240315" US) TO DUS
           MOVE FUNCTION LOCALE-DATE("20240315" GER) TO DDE
           MOVE FUNCTION LOCALE-TIME("143000" US) TO TUS
           MOVE FUNCTION LOCALE-TIME("143000" GER) TO TDE
           IF DUS NOT = DDE DISPLAY "DATE US/DE DIFFER"
           ELSE DISPLAY "DATE US/DE SAME" END-IF
           SET LOCALE LC_TIME TO GER
           MOVE FUNCTION LOCALE-DATE("20240315") TO DCUR
           MOVE FUNCTION LOCALE-TIME("143000") TO TCUR
           IF DCUR = DDE DISPLAY "DATE CURRENT=DE"
           ELSE DISPLAY "DATE CURRENT BAD" END-IF
           IF TCUR = TDE DISPLAY "TIME CURRENT=DE"
           ELSE DISPLAY "TIME CURRENT BAD" END-IF
           MOVE FUNCTION LOCALE-DATE("20240315" US) TO DCUR
           IF DCUR = DUS DISPLAY "DATE ARG WINS"
           ELSE DISPLAY "DATE ARG BAD" END-IF
           SET LOCALE LC_COLLATE LC_MONETARY TO US
           MOVE FUNCTION LOCALE-DATE("20240315") TO DCUR
           IF DCUR = DDE DISPLAY "DATE LC_TIME ONLY"
           ELSE DISPLAY "DATE OTHER CATS LEAK" END-IF
           SET LOCALE LC_TIME TO US
           MOVE FUNCTION LOCALE-TIME("143000") TO TCUR
           IF TCUR = TUS DISPLAY "TIME CURRENT=US"
           ELSE DISPLAY "TIME CURRENT BAD" END-IF
           STOP RUN.
