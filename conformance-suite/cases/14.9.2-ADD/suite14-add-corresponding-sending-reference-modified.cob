      *>--- conformance-case
      *> id: suite14-add-corresponding-sending-reference-modified
      *> rules: [2002-SR-14.8.2.2-6, 2014-SR-14.9.2.2-6,
      *>    SR-14.9.2.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_add_corresponding_group_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.2.2 SR6 (§2002:14.8.2.2 SR6, §2023:14.9.2.3 SR6):
      *> identifier-4 and identifier-5 "shall be alphanumeric group
      *> items, national group items," or groups of the other kinds the
      *> rule lists.
      *> Identifier-4 is a reference-modified group: an elementary item
      *> (§2014:8.4.2.3.3), no group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WDE1767F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A   PIC 9(2)     VALUE 5.
          05 B   PIC X(2)     VALUE "BB".
       01 G2.
          05 A   PIC 9(2)     VALUE 20.
          05 C   PIC X(2)     VALUE "CC".
       01 NN     PIC N(4)     VALUE N"0520".
       01 XX     PIC X(4)     VALUE "0520".
       01 ED     PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD CORRESPONDING G1 (1:4) TO G2
           MOVE A OF G2 TO ED
           DISPLAY "A=" ED
           STOP RUN.
