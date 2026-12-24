      *>--- conformance-case
      *> id: suite23_flag_14_all
      *> rules: [GR-7.3.15.4-4, GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_default_is_off
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a): "ALL. All of the options apply."
      *> ALL stands for the options, here VALUE-ZERO.
      *> The warning changes no result, so the output shows the program
      *> at work and the warning is judged beside it.
      *> Fails if the text is not flagged, or if a flag changes what
      *> the program does.
      *> The marked line is flagged. The control,
      *> suite23_flag_14_default_is_off, is the same program without
      *> the directive: its marked line draws no flag. Fails if the
      *> compiler reports no diagnostic at the marked line that it does
      *> not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 ALL ON
<<     01 E PIC ZZ9 VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
