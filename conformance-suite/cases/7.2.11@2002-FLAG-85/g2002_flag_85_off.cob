      *>--- conformance-case
      *> id: g2002_flag_85_off
      *> rules: [2002-GR-7.2.11.3-3, 2014-GR-7.3.12.3-3]
      *> accept: [2002, 2014]
      *> flag: {kind: directive, at: [2002, 2014]}
      *> control: g2002_flag_85_off_control
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.3 GR3 (§2014:7.3.12.3 GR3): "If OFF is specified,
      *> flagging for the selected option or options is disabled."
      *> All the options are on, and the marked DIVIDE is what GR4 d)
      *> flags: a REMAINDER phrase, a quotient without a sign and
      *> operands with one. OFF for another option, NUMVAL, leaves the
      *> statement flagged. In the control, g2002_flag_85_off_control,
      *> OFF is for DIVIDE, and the marked line draws no flag.
      *> The warning changes no result: 17 by 5 is 3, remainder 2.
      *> Fails if OFF for one option turns every option off, or, by the
      *> control, if OFF turns none off.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G02F85O.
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
       >>FLAG-85 NUMVAL OFF
<<         DIVIDE DA BY DB GIVING DQ REMAINDER DR
           MOVE DQ TO DQ-E
           MOVE DR TO DR-E
           DISPLAY DQ-E DR-E
           STOP RUN.
