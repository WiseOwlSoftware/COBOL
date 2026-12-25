      *>--- conformance-case
      *> id: pb8332-national-element-opposite-one-byte-ok
      *> rules: [GR-8.5.1.12.3-p2, GR-8.5.1.12.1-p4,
      *>    2014-GR-8.5.1.9.2-p2, 2014-GR-8.5.1.9-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of pb8332-national-element-opposite-one-byte: an
      *> element of R has as many bytes as a national character, so the
      *> tables match and the groups are moved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8332RC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NW PIC N.
       01 NB CONSTANT AS BYTE-LENGTH OF NW.
       01 V.
          05 VP PIC X(3) VALUE "ABC".
          05 VT OCCURS DYNAMIC CAPACITY IN VC FROM 1 TO 6.
             10 VN PIC N USAGE NATIONAL.
       01 R.
          05 RP PIC X(3).
          05 RT OCCURS 3.
             10 RX PIC X(NB).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE V TO R.
           DISPLAY RP.
           STOP RUN.
