      *>--- conformance-case
      *> id: 2002-GR-14_8_45_3-2
      *> rules: [2002-GR-14.8.45.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.45.3 GR2 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOWUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       01 Y PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "IN USE"
           ADD 1 TO Y
               ON SIZE ERROR DISPLAY "PHRASE"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-ADD
           DISPLAY "Y=" Y
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           COMPUTE X = X + 1
           DISPLAY "DONE"
           STOP RUN.
