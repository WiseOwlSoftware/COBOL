      *>--- conformance-case
      *> id: flag_02_off_for_other_options_control
      *> rules: [GR-7.3.14.4-3, 2014-GR-7.3.11.3-3,
      *>    2014-GR-7.3.11.3-1, GR-7.3.14.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR3 (§2014:7.3.11.3 GR3): "If OFF is specified,
      *> flagging for the selected option or options is disabled."
      *> All the options are on, and one directive turns off two; the
      *> one of the marked line is named second. The control of
      *> flag_02_off_for_other_options, which fails when the marked
      *> line is flagged here too.
      *> §2014:7.3.11.3 GR1: the mechanism flags the incompatibilities
      *> "for the selected option"; that of the marked line is not
      *> selected, and three others are.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF08C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XX/XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO AE
       >>FLAG-02 ALL ON
       >>FLAG-02 I-O-STATUS-07 MOVE-TO-SAME-NAME OFF
<<         MOVE AE TO AE
           DISPLAY "END"
           STOP RUN.
