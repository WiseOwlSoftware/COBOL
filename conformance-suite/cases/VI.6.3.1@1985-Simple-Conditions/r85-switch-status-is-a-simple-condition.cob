      *>--- conformance-case
      *> id: r85-switch-status-is-a-simple-condition
      *> rules: [1985-GR-VI.6.3.1-p1, 1985-SR-IV.4.2.2.1.1.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1: "The simple conditions are the relation,
      *> class, condition-name, switch-status, and sign conditions. A
      *> simple condition has a truth value of true or false."
      *> The switch is set to each position. Its two condition-names
      *> are written as conditions, alone and after NOT: U for the on
      *> status, D for the off status, N where NOT of the name before
      *> it is true (a condition-name "will reflect an on status if the
      *> ON phrase is specified, or an off status if the OFF phrase is
      *> specified", §1985:VI.6.23.4 GR6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85SWCN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW
               ON STATUS IS SW-UP
               OFF STATUS IS SW-DOWN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           SET SW TO ON.
           PERFORM TEST-STATUS.
           DISPLAY "ON  " R.
           SET SW TO OFF.
           PERFORM TEST-STATUS.
           DISPLAY "OFF " R.
           STOP RUN.
       TEST-STATUS.
           MOVE "----" TO R.
           IF SW-UP MOVE "U" TO R (1:1).
           IF NOT SW-UP MOVE "N" TO R (2:1).
           IF SW-DOWN MOVE "D" TO R (3:1).
           IF NOT SW-DOWN MOVE "N" TO R (4:1).
