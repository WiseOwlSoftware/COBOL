      *>--- conformance-case
      *> id: suite14_flag_02_all_off
      *> rules: [GR-7.3.14.4-3, 2014-GR-7.3.11.3-3, GR-7.3.14.4-2,
      *>    2014-GR-7.3.11.3-2]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: suite14_flag_02_all_off_control
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled." The option is turned
      *> on, and the MOVE of an alphanumeric-edited item to itself (GR4
      *> d) follows; in the control, OFF for ALL of the options stands
      *> between them.
      *> The marked line is flagged. The control,
      *> suite14_flag_02_all_off_control, is the same program with OFF
      *> for the option: its marked line draws no flag. Fails if the
      *> compiler reports no diagnostic at the marked line that it does
      *> not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14F2AOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XX/XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO AE
           DISPLAY AE
       >>FLAG-02 MOVE-TO-SAME-NAME ON
<<         MOVE AE TO AE
           DISPLAY "END"
           STOP RUN.
