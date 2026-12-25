      *>--- conformance-case
      *> id: suite23_flag_02_on_to_the_end_of_the_group
      *> rules: [GR-7.3.14.4-2, GR-7.3.14.4-3, 2014-GR-7.3.11.3-2]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: suite23_flag_02_on_to_the_end_of_the_group_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR2: "If ON is explicitly or implicitly
      *> specified for an option, the warning mechanism is enabled for
      *> that option for all text that follows until the end of the
      *> compilation group is reached, a FLAG-02 directive is
      *> encountered that turns off all flagging options, or a FLAG-02
      *> directive is encountered that turns off that option."
      *> MOVE-TO-SAME-NAME is enabled in the first program, ON implied,
      *> and OFF for another option leaves it enabled. The one
      *> statement it flags stands in the second program of the
      *> compilation group: a MOVE of an alphanumeric-edited item to
      *> itself (GR4 d).
      *> The warning changes no result, so the output shows the program
      *> at work and the warning is judged beside it.
      *> Fails if the option ends with the program that has the
      *> directive, or if OFF for another option turns it off.
      *> The marked line is flagged. The control,
      *> suite23_flag_02_on_to_the_end_of_the_group_control, is the
      *> same program with OFF for the option itself in place of the
      *> other option: its marked line draws no flag. Fails if the
      *> compiler reports no diagnostic at the marked line that it does
      *> not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F02ON.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 MOVE-TO-SAME-NAME
           DISPLAY "FIRST"
       >>FLAG-02 I-O-STATUS-07 OFF
           CALL "S23F02O2"
           STOP RUN.
       END PROGRAM S23F02ON.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F02O2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC XBX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO A
           DISPLAY "[" A "]"
<<         MOVE A TO A
           DISPLAY "SECOND"
           GOBACK.
       END PROGRAM S23F02O2.
