      *>--- conformance-case
      *> id: 2002-RV-15_49-p2
      *> rules: [2014-RV-15.58-p2, 2002-RV-15.50-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type numeric of MIDRANGE (§2002:15.50 p2): it is an arithmetic
      *> operand and gives the fraction its value has. (4 + 1) / 2 is
      *> 2.5. Of type integer the first line is 2.00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDRNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R      PIC S99V99 VALUE 0.
       01 WS-E      PIC -9.99.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION MIDRANGE (1 4 3)
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           COMPUTE WS-R = FUNCTION MIDRANGE (1 4) * 2
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           IF FUNCTION MIDRANGE (2 3) > 2
               DISPLAY "GT"
           ELSE
               DISPLAY "NOT GT"
           END-IF
           STOP RUN.
