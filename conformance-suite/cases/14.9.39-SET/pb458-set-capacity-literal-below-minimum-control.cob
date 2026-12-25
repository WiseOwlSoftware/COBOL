      *>--- conformance-case
      *> id: pb458-set-capacity-literal-below-minimum-control
      *> rules: [SR-14.9.39.3-30, 2014-SR-14.9.35.2-30]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> Control of pb458-set-capacity-literal-below-minimum: integer-1
      *> is not less than the minimum capacity.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB458N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO
              10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-CAP TO 2
           DISPLAY "DONE"
           STOP RUN.
