      *>--- conformance-case
      *> id: suite23_flag_14_on_to_the_end_of_the_group
      *> rules: [GR-7.3.15.4-1, GR-7.3.15.4-2, GR-7.3.15.4-3]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_on_to_the_end_of_the_group_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR1: the warning mechanism "flags the
      *> incompatibilities potentially affecting existing programs for
      *> the selected option". GR2: "If ON is explicitly or implicitly
      *> specified for an option, the warning mechanism is enabled for
      *> that option for all text that follows until the end of the
      *> compilation group is reached, a FLAG-14 directive is
      *> encountered that turns off all flagging options, or a FLAG-14
      *> directive is encountered that turns off that option."
      *> VALUE-ZERO is enabled in the first program, ON implied, and
      *> OFF for another option leaves it enabled. The one clause it
      *> flags stands in the second program of the compilation group:
      *> VALUE ZERO of a numeric-edited data item.
      *> The warning changes no result, so the output shows the program
      *> at work and the warning is judged beside it.
      *> Fails if the option ends with the program that has the
      *> directive, or if OFF for another option turns it off.
      *> The marked line is flagged. The control,
      *> suite23_flag_14_on_to_the_end_of_the_group_control, is the
      *> same program with OFF for the option itself in place of the
      *> other option: its marked line draws no flag. Fails if the
      *> compiler reports no diagnostic at the marked line that it does
      *> not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 VALUE-ZERO
       01 W-A PIC X(5) VALUE "FIRST".
       >>FLAG-14 READ-PREVIOUS OFF
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-A
           CALL "S23F14O2"
           STOP RUN.
       END PROGRAM S23F14ON.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14O2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 E PIC ZZ9 VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           GOBACK.
       END PROGRAM S23F14O2.
