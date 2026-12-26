      *>--- conformance-case
      *> id: GR-8_5_1_12_3-p2-control
      *> rules: [GR-8.5.1.12.3-p2, 2014-GR-8.5.1.9.2-p2, GR-8.5.1.12.2-p1,
      *>    2014-GR-8.5.1.9.1-p1, 2014-GR-8.5.1.8.1-p1,
      *>    GR-8.5.1.11.2-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.3 p2: the elements of T and V are compatible and
      *> of equal length, so the tables match and the groups may be
      *> moved. V receives the values of T. The control of
      *> GR-8_5_1_12_3-p2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 T OCCURS DYNAMIC CAPACITY IN C1 FROM 1.
             10 TA PIC X DYNAMIC LENGTH.
             10 TB PIC X(2).
       01 G2.
          05 U OCCURS DYNAMIC CAPACITY IN C2 FROM 1.
             10 UB PIC X(2).
             10 UA PIC X DYNAMIC LENGTH.
       01 G3.
          05 V OCCURS DYNAMIC CAPACITY IN C3 FROM 1.
             10 VA PIC X DYNAMIC LENGTH.
             10 VB PIC X(2).
       PROCEDURE DIVISION.
           MOVE "ABC" TO TA (1)
           MOVE "XY" TO TB (1)
           MOVE G1 TO G3
           DISPLAY "[" VA (1) "][" VB (1) "]"
           STOP RUN.
