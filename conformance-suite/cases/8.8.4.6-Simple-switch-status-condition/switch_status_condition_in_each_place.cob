      *>--- conformance-case
      *> id: switch_status_condition_in_each_place
      *> rules: [FMT-8.8.4.6.2, GR-8.8.4.6.3-1, FMT-8.4.4.2,
      *>    GR-8.4.4.1-p3, FMT-8.8.4.10.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.6.2 and §2023:8.8.4.6.3 GR1: the condition is a
      *> condition-name alone, and "The result of the test is true if
      *> the switch is set to the specified position corresponding to
      *> condition-name-1." SET puts the switch to a position
      *> (§2023:14.9.39.4 GR5). The condition-name of the on status and
      *> that of the off status are tested after each SET, in IF,
      *> negated, in EVALUATE and in PERFORM UNTIL.
      *> Fails if a condition-name does not follow the switch, or is
      *> true for the other position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW-1
               ON STATUS IS SW-IS-ON
               OFF STATUS IS SW-IS-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  E PIC 9B.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW-1 TO ON
           PERFORM SHOW-P
           SET SW-1 TO OFF
           PERFORM SHOW-P
           PERFORM UNTIL SW-IS-ON OR N > 5
               ADD 1 TO N
               IF N = 3 SET SW-1 TO ON END-IF
           END-PERFORM
           MOVE N TO E
           DISPLAY E
           STOP RUN.
       SHOW-P.
           IF SW-IS-ON DISPLAY "ON"
           ELSE DISPLAY "ON IS FALSE" END-IF
           IF SW-IS-OFF DISPLAY "OFF"
           ELSE DISPLAY "OFF IS FALSE" END-IF
           IF NOT SW-IS-ON DISPLAY "NOT ON"
           ELSE DISPLAY "NOT ON IS FALSE" END-IF
           EVALUATE TRUE
               WHEN SW-IS-ON DISPLAY "WHEN ON"
               WHEN SW-IS-OFF DISPLAY "WHEN OFF"
           END-EVALUATE.
