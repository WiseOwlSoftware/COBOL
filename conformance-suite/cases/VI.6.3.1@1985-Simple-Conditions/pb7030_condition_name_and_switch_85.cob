      *>--- conformance-case
      *> id: pb7030_condition_name_and_switch_85
      *> rules: [1985-GR-VI.6.3.1.3-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.3 p3 - a condition-name is tested by the rules
      *> of a relation condition between the conditional variable and
      *> each value. Alphanumeric variable CODE-1 with names for a single
      *> value and a list of values: L1 CODE-1 "B" is in LOW-RANGE
      *> ("A" "B" "C") and not the single value ZED ("Z"); L2 CODE-1 "Z" is ZED, not
      *> LOW; and the numeric variable N (VALUE 7) is in RANGE-N
      *> (5 THRU 9), where a numeric comparison is algebraic.
      *> The switch-status condition (§1985:VI.6.3.1.4) is not
      *> tested: its switch is "defined and named by the implementor"
      *> (§1985:C.2 item 5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030C2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CODE-1 PIC X VALUE "B".
           88  LOW-RANGE VALUE "A" "B" "C".
           88  ZED VALUE "Z".
       01  N PIC 99 VALUE 7.
           88  RANGE-N VALUE 5 THRU 9.
       PROCEDURE DIVISION.
       P1.
           IF LOW-RANGE AND NOT ZED DISPLAY "L1 LOW" ELSE
              DISPLAY "L1 BAD".
           IF RANGE-N DISPLAY "L1 IN RANGE" ELSE DISPLAY "L1 OUT".
           MOVE "Z" TO CODE-1.
           IF ZED AND NOT LOW-RANGE DISPLAY "L2 ZED" ELSE
              DISPLAY "L2 BAD".
           MOVE 10 TO N.
           IF RANGE-N DISPLAY "L2 IN RANGE" ELSE DISPLAY "L2 OUT".
           STOP RUN.
