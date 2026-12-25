      *>--- conformance-case
      *> id: g2002_flag_85_off_control
      *> rules: [2002-GR-7.2.11.3-3, 2014-GR-7.3.12.3-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.3 GR3 (§2014:7.3.12.3 GR3): "If OFF is specified,
      *> flagging for the selected option or options is disabled."
      *> The control of g2002_flag_85_off: the same program with OFF for
      *> DIVIDE, the option that flags the marked statement. That test
      *> fails when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G02F85C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DA PIC S99 VALUE 17.
       01 DB PIC S99 VALUE 5.
       01 DQ PIC 99.
       01 DR PIC 99.
       01 DQ-E PIC Z9.
       01 DR-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-85 ALL ON
       >>FLAG-85 DIVIDE OFF
<<         DIVIDE DA BY DB GIVING DQ REMAINDER DR
           MOVE DQ TO DQ-E
           MOVE DR TO DR-E
           DISPLAY DQ-E DR-E
           STOP RUN.
