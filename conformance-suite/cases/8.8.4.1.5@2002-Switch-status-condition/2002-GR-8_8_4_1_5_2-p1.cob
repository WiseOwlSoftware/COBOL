      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_5_2-p1
      *> rules: [2002-GR-8.8.4.1.5.2-p1, 2002-FMT-8.8.4.1.5.1,
      *>    2014-FMT-8.8.4.1.5.1, 2002-GR-14.8.35.3-4,
      *>    2002-GR-8.8.4.1-p1, 2014-GR-8.8.4.1-p1, GR-8.8.4.2.1-p2,
      *>    GR-8.8.4.6.3-1, 1985-GR-VI.6.3.1-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.5.2: "The result of the test is true if the
      *> switch is set to the specified position corresponding to
      *> condition-name-1." §2002:14.8.35.3 GR4: after SET of the
      *> mnemonic-name, a condition-name of the switch "will reflect
      *> an on status if the ON phrase is specified, or an off status
      *> if the OFF phrase is specified".
      *> The switch is set to each position in turn, and to the first
      *> again. Each time both condition-names are tested, alone and
      *> after NOT: U for the on status, D for the off status, N where
      *> NOT of the name before it is true. A test that does not
      *> follow the switch, or that takes one name for the other,
      *> shows another line.
      *> The second four characters are of the same tests with the
      *> condition-names in parentheses, once and twice: "The inclusion
      *> in parentheses of simple conditions does not change the simple
      *> condition truth value" (§2002:8.8.4.1). A compiler that takes
      *> a name in parentheses for an operand refuses it or shows
      *> other characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW
               ON STATUS IS SW-UP
               OFF STATUS IS SW-DOWN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(4).
       01 R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW TO ON
           PERFORM TEST-STATUS
           DISPLAY "ON  " R " " R2
           SET SW TO OFF
           PERFORM TEST-STATUS
           DISPLAY "OFF " R " " R2
           SET SW TO ON
           PERFORM TEST-STATUS
           DISPLAY "ON  " R " " R2
           STOP RUN.
       TEST-STATUS.
           MOVE "----" TO R
           IF SW-UP MOVE "U" TO R (1:1) END-IF
           IF NOT SW-UP MOVE "N" TO R (2:1) END-IF
           IF SW-DOWN MOVE "D" TO R (3:1) END-IF
           IF NOT SW-DOWN MOVE "N" TO R (4:1) END-IF
           MOVE "----" TO R2
           IF (SW-UP) MOVE "U" TO R2 (1:1) END-IF
           IF NOT (SW-UP) MOVE "N" TO R2 (2:1) END-IF
           IF ((SW-DOWN)) MOVE "D" TO R2 (3:1) END-IF
           IF NOT ((SW-DOWN)) MOVE "N" TO R2 (4:1) END-IF.
