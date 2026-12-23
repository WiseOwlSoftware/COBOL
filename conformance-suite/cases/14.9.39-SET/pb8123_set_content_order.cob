      *>--- conformance-case
      *> id: pb8123_set_content_order
      *> rules: [GR-14.9.39.4-32, GR-14.6.4-7, 2014-GR-14.9.35.3-32,
      *>    2014-GR-14.6.4-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8123. ISO 14.6.4 GR7 (2014 14.6.4 GR7):
      *> identifiers "are evaluated in left to right order as the
      *> first operation of the execution of that statement" unless
      *> the statement says otherwise, and SET format 15 (14.9.39.4
      *> GR32 to GR36, 2014 14.9.35.3) does not. So E1(IDX) and
      *> E1(IDX + 1) are identified with IDX = 2, before IDX is
      *> stored: A sets E1(2) and B then sets E1(3) to 9, the value
      *> of PIC 9 farthest from zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8123SC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX PIC 9 VALUE 2.
       01 T1.
          05 E1 PIC 9 OCCURS 9 VALUE 5.
       PROCEDURE DIVISION.
           SET CONTENT OF IDX E1(IDX) TO FARTHEST-FROM-ZERO
           DISPLAY "A=" T1 " " IDX
           MOVE 2 TO IDX
           SET CONTENT OF IDX E1(IDX + 1)
               TO FARTHEST-FROM-ZERO
           DISPLAY "B=" T1 " " IDX
           STOP RUN.
