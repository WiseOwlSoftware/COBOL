      *>--- conformance-case
      *> id: pb8121_initialize_order
      *> rules: [GR-14.9.20.4-3, 2002-GR-14.8.19.3-3,
      *>    2014-GR-14.9.19.3-3, 1985-GR-VI.6.17.4-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8121. ISO 14.9.20.4 GR3 (2002 14.8.19.3 GR3, 2014
      *> 14.9.19.3 GR3): several identifier-1 give the results of a
      *> separate INITIALIZE statement for each, in the order
      *> specified; 1985 VI.6.17.4 GR2 and GR6 with VI.6.19.4 GR2
      *> give the same order. A: IDX is 0 when E1(IDX + 1) is
      *> identified, so E1(1) becomes 0. B: IDX is 3, so E1(3) and
      *> E1(4) become 3. A subscript evaluated at the start gives
      *> E1(3) in A and E1(2) in B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8121IO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX PIC 9 VALUE 2.
       01 T1.
          05 E1 PIC 9 OCCURS 4 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-1.
           INITIALIZE IDX E1(IDX + 1)
           DISPLAY "A=" T1 " " IDX
           MOVE "7777" TO T1
           MOVE 1 TO IDX
           INITIALIZE IDX E1(IDX) E1(IDX + 1)
               REPLACING NUMERIC DATA BY 3
           DISPLAY "B=" T1 " " IDX
           STOP RUN.
