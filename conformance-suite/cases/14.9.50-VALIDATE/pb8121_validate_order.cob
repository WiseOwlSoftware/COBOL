      *>--- conformance-case
      *> id: pb8121_validate_order
      *> rules: [GR-14.9.50.4-3, 2002-GR-14.8.46.3-3,
      *>    2014-GR-14.9.46.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8121. ISO 14.9.50.4 GR3 (2002 14.8.46.3 GR3, 2014
      *> 14.9.46.3 GR3): several identifier-1 give the results of a
      *> separate VALIDATE statement for each, in the order
      *> specified. Validating SRC stores 2 in its destination IDX,
      *> so the second operand is E1(3), whose destination OUTV gets
      *> 6. A subscript evaluated at the start gives E1(2) and 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8121VA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX PIC 9 VALUE 1.
       01 OUTV PIC 9 VALUE 0.
       01 SRC PIC 9 VALUE 2 DESTINATION IS IDX.
       01 T1.
          05 E1 PIC 9 OCCURS 4 DESTINATION IS OUTV.
       PROCEDURE DIVISION.
           MOVE "4567" TO T1
           VALIDATE SRC E1(IDX + 1)
           DISPLAY "IDX=" IDX " OUT=" OUTV
           STOP RUN.
