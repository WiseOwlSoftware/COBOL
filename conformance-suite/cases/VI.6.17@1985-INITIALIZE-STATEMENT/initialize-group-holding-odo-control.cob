      *>--- conformance-case
      *> id: initialize-group-holding-odo-control
      *> rules: [1985-SR-VI.6.17.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> initialize-group-holding-odo:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITODO-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 GRP.
          05 T OCCURS 1 TO 3 TIMES DEPENDING ON N PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACE TO GRP.
           DISPLAY "OK".
           STOP RUN.
