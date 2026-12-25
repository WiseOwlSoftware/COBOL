      *>--- conformance-case
      *> id: set-capacity-literal-above-expected
      *> rules: [SR-14.9.39.3-30, 2014-SR-14.9.35.2-30]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: set-capacity-literal-above-expected-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR30. Integer-1 of the marked SET statement,
      *> 11, is greater than the expected capacity of the table, 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCAE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO
              10.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET WS-CAP TO 11
           DISPLAY "DONE"
           STOP RUN.
