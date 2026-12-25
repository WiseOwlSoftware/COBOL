      *>--- conformance-case
      *> id: GR-8_5_1_12_3-p2
      *> rules: [GR-8.5.1.12.3-p2, 2014-GR-8.5.1.9.2-p2, GR-8.5.1.12.2-p1,
      *>    2014-GR-8.5.1.9.1-p1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the two
      *>    descriptions are in the text"}
      *> control: GR-8_5_1_12_3-p2-control
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.3 p2, §2014:8.5.1.9.2 p2: "Two corresponding
      *> tables match when the byte length of their elements is equal
      *> and their elements are compatible." The elements of T and U are
      *> both two bytes long, a dynamic-length item counting as zero,
      *> but their dynamic-length items start at the positions 0 and 2,
      *> so the elements are not compatible, and the marked MOVE is not
      *> allowed.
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
<<         MOVE G1 TO G2
           DISPLAY "[" VA (1) "][" VB (1) "]"
           STOP RUN.
