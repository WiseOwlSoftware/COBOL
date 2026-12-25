      *>--- conformance-case
      *> id: flag_02_off_for_other_options
      *> rules: [GR-7.3.14.4-3, 2014-GR-7.3.11.3-3]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_off_for_other_options_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR3 (§2014:7.3.11.3 GR3): "If OFF is specified,
      *> flagging for the selected option or options is disabled."
      *> All the options are on, and one directive turns off two
      *> others. The control is flag_02_off_for_other_options_control:
      *> all the options are on, and one directive turns off two; the
      *> one of the marked line is named second.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XX/XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO AE
       >>FLAG-02 ALL ON
       >>FLAG-02 I-O-STATUS-07 TERMINATE-WITH-VARYING OFF
<<         MOVE AE TO AE
           DISPLAY "END"
           STOP RUN.
