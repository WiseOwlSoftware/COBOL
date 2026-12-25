      *>--- conformance-case
      *> id: move_signaling_nan_between_byte_orders
      *> rules: [2014-GR-14.9.24.3-6, GR-14.9.25.4-6]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-18]
      *> source-format: fixed
      *>---
      *> §2014:14.9.24.3 GR6 c), §2023:14.9.25.4 GR6 c): "When the usage
      *> specifications of the receiving data item differ from those of
      *> the sending operand only in endianness specifications, the data
      *> in the sending operand is transferred to the receiving data
      *> item in the endianness of the receiving operand, but without
      *> any other change to the data."
      *> A signaling NaN stays signaling in both directions. A move by
      *> way of a wider format makes it quiet.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSNBO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BL USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT VALUE 1.
       01  BR USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF BL TO FLOAT-NOT-A-NUMBER-SIGNALING
           MOVE BL TO BR
           IF BR IS FLOAT-NOT-A-NUMBER-SIGNALING
               DISPLAY "LEFT TO RIGHT UNCHANGED"
           ELSE
               DISPLAY "LEFT TO RIGHT CHANGED"
           END-IF
           MOVE 1 TO BL BR
           SET CONTENT OF BR TO FLOAT-NOT-A-NUMBER-SIGNALING
           MOVE BR TO BL
           IF BL IS FLOAT-NOT-A-NUMBER-SIGNALING
               DISPLAY "RIGHT TO LEFT UNCHANGED"
           ELSE
               DISPLAY "RIGHT TO LEFT CHANGED"
           END-IF
           STOP RUN.
