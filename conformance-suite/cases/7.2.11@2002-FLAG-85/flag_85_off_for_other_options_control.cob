      *>--- conformance-case
      *> id: flag_85_off_for_other_options_control
      *> rules: [2002-GR-7.2.11.3-3, 2014-GR-7.3.12.3-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.3 GR3 (§2014:7.3.12.3 GR3): "If OFF is specified,
      *> flagging for the selected option or options is disabled."
      *> All the options are on, and one directive turns off three; the
      *> one of the marked line stands between two others. The control
      *> of flag_85_off_for_other_options, which fails when the marked
      *> line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF24C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DA PIC S99 VALUE 17.
       01 DB PIC 99 VALUE 5.
       01 DQ PIC 99.
       01 DR PIC 99 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-85 ALL ON
       >>FLAG-85 NUMVAL DIVIDE SET OFF
<<         DIVIDE DA BY DB GIVING DQ REMAINDER DR
           IF DQ = 3 AND DR = 2
               DISPLAY "3 2"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
