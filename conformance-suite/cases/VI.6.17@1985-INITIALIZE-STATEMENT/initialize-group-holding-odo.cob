      *>--- conformance-case
      *> id: initialize-group-holding-odo
      *> rules: [1985-SR-VI.6.17.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: initialize-group-holding-odo-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 GRP.
          05 T OCCURS 1 TO 3 TIMES DEPENDING ON N PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INITIALIZE GRP.
           DISPLAY "OK".
           STOP RUN.
