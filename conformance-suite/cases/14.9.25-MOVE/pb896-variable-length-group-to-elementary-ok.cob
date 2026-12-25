*>--- conformance-case
*> id: pb896-variable-length-group-to-elementary-ok
*> rules: [2014-GR-8.5.1.9-p2, SR-8.5.1.12.1-p2, SR-14.9.25.3-9,
*>    2014-SR-14.9.24.2-9]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
*> The control of pb896-variable-length-group-to-elementary: the
*> receiving operand is a group that is compatible with VLG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB896NEGVLGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VLG.
          05 VE           PIC X(1) OCCURS DYNAMIC CAPACITY IN VCAP.
       01 R-GRP.
          05 RE           PIC X(1) OCCURS 4 VALUE "-".
       PROCEDURE DIVISION.
           MOVE "A" TO VE (1)
           MOVE VLG TO R-GRP
           DISPLAY "R=[" R-GRP "]"
           STOP RUN.
