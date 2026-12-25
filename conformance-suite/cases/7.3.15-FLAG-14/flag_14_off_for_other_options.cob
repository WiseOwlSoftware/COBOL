      *>--- conformance-case
      *> id: flag_14_off_for_other_options
      *> rules: [GR-7.3.15.4-3]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_off_for_other_options_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled."
      *> All the options are on, and one directive turns off three
      *> others. The control is flag_14_off_for_other_options_control:
      *> all the options are on, and one directive turns off three; the
      *> one of the marked line stands between two others.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 ALL ON
       >>FLAG-14 READ-PREVIOUS VALUE-ZERO EVALUATE OFF
<<     01 E PIC ZZ9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
