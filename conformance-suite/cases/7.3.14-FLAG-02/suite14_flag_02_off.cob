      *>--- conformance-case
      *> id: suite14_flag_02_off
      *> rules: [GR-7.3.14.4-3, 2014-GR-7.3.11.3-3, GR-7.3.14.4-2,
      *>    2014-GR-7.3.11.3-2, GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: suite14_flag_02_off_control
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled." All the options are
      *> on, and the MOVE of an alphanumeric-edited item to itself (GR4
      *> d) follows. OFF for another option leaves it flagged; in the
      *> control, OFF is for the option that flags it.
      *> The marked line is flagged. The control,
      *> suite14_flag_02_off_control, is the same program with OFF for
      *> the option: its marked line draws no flag. Fails if the
      *> compiler reports no diagnostic at the marked line that it does
      *> not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14F2OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XX/XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO AE
           DISPLAY AE
       >>FLAG-02 ALL ON
       >>FLAG-02 I-O-STATUS-07 OFF
<<         MOVE AE TO AE
           DISPLAY "END"
           STOP RUN.
