      *>--- conformance-case
      *> id: suite23_flag_02_on_to_the_end_of_the_group
      *> rules: [GR-7.3.14.4-2]
      *> accept: {from: 2023}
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
           MOVE A TO A
           DISPLAY "SECOND"
           GOBACK.
       END PROGRAM S23F02O2.
