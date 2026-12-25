      *>--- conformance-case
      *> id: set-capacity-literal-above-expected-control
      *> rules: [SR-14.9.39.3-30, 2014-SR-14.9.35.2-30]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> requires: [A.4.4]
      *>---
      *> Control of set-capacity-literal-above-expected: integer-1 is
      *> the expected capacity.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCAE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO
              10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-CAP TO 10
           DISPLAY "DONE"
           STOP RUN.
