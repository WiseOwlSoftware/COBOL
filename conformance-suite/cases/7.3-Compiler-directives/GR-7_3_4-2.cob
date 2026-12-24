      *>--- conformance-case
      *> id: GR-7_3_4-2
      *> rules: [GR-7.3.4-2]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:7.3.4 GR2 (Compiler directives). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:7.3.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRORD2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 E1 PIC X OCCURS DYNAMIC CAPACITY IN C1 FROM 1 TO 2.
       01 G2.
          05 E2 PIC X OCCURS DYNAMIC CAPACITY IN C2 FROM 1 TO 2.
       01 G3.
          05 E3 PIC X OCCURS DYNAMIC CAPACITY IN C3 FROM 1 TO 2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OVF-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-OVERFLOW.
       OVF-PARA.
           DISPLAY "OVERFLOW".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
       >>TURN EC-BOUND-OVERFLOW CHECKING ON
           DISPLAY "STEP 1"
           MOVE "A" TO E1(3)
       >>TURN EC-BOUND-OVERFLOW CHECKING OFF
           DISPLAY "STEP 2"
           MOVE "B" TO E2(3)
       >>TURN EC-BOUND-OVERFLOW CHECKING ON
           DISPLAY "STEP 3"
           MOVE "C" TO E3(3)
           DISPLAY "END"
           STOP RUN.
