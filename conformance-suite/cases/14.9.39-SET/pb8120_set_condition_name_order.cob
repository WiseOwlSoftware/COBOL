      *>--- conformance-case
      *> id: pb8120_set_condition_name_order
      *> rules: [GR-14.9.39.4-8, 2002-GR-14.8.35.3-7,
      *>    2014-GR-14.9.35.3-8, 1985-GR-VI.6.23.4-8, SR-14.9.39.3-7,
      *>    2014-SR-14.9.35.2-7, 2002-SR-14.8.35.2-7,
      *>    1985-SR-IV.4.3.8.6-p4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Fails if the conditional variable of a later condition-name
      *> is identified before the earlier one is set.
      *> kb/Work PB8120. ISO 14.9.39.4 GR8 (2002 14.8.35.3 GR7, 2014
      *> 14.9.35.3 GR8, 1985 VI.6.23.4 GR8): several condition-names
      *> give the results of a separate SET statement for each, in
      *> the order specified. So the second condition-name is
      *> identified after the first is stored. A: IDX is 3 when
      *> E1(IDX + 1) is identified, so E1(4) becomes 2 (a subscript
      *> evaluated at the start gives E1(2), 1211). B: IDX is 3
      *> again, so E1(3) becomes 2 and E1(2) becomes 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8120CN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 PIC 9 OCCURS 4 VALUE 1.
             88 IS2 VALUE 2.
             88 IS3 VALUE 3.
       01 IDX PIC 9 VALUE 1.
          88 IDX3 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-1.
           SET IDX3 IS2(IDX + 1) TO TRUE
           DISPLAY "A=" T1 " " IDX (1:)
           MOVE 1 TO IDX
           SET IDX3 IS2(IDX) IS3(IDX - 1) TO TRUE
           DISPLAY "B=" T1 " " IDX (1:)
           STOP RUN.
