      *>--- conformance-case
      *> id: l1c20-capacity-register-add-receiver-control
      *> rules: [SR-13.18.38.3-32, 2014-SR-13.18.38.2-32]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of l1c20-capacity-register-add-receiver: the same
      *> program with the capacity item as the sending operand of the
      *> ADD statement and N as its receiving item. T has its least
      *> capacity, 2, so N becomes 1 + 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 T.
          05 T-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN T-CAP
                 FROM 2 TO 9.
       PROCEDURE DIVISION.
       MAIN.
           ADD T-CAP TO N.
           IF N = 3 DISPLAY "OK" ELSE DISPLAY "WRONG".
           STOP RUN.
