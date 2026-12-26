      *>--- conformance-case
      *> id: flag_14_off_for_other_options_control
      *> rules: [GR-7.3.15.4-3, GR-7.3.15.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled."
      *> All the options are on, and one directive turns off three; the
      *> one of the marked line stands between two others. The control
      *> of flag_14_off_for_other_options, which fails when the marked
      *> line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF22C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 ALL ON
       >>FLAG-14 READ-PREVIOUS VALUE-EDITING EVALUATE OFF
<<     01 E PIC ZZ9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
