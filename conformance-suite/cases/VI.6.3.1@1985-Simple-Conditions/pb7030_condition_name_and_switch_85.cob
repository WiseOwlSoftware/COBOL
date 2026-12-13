      *>--- conformance-case
      *> id: pb7030_condition_name_and_switch_85
      *> rules: [1985-GR-VI.6.3.1.3-p3, 1985-GR-VI.6.3.1.4-p2]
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
      *> §1985:VI.6.3.1.4 p2 - the switch-status test is true when the
      *> switch is set to the position of the condition-name: after
      *> SET SW1 TO ON, SW1-ON is true and SW1-OFF false (L3); after
      *> SET SW1 TO OFF the reverse (L4). SWITCH-1 is the implementor's
      *> external switch (§1985:VI.6.23.3 SR5; docs/conformance/7/
      *> DOC-A.1-191.md).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030C2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF.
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
           SET SW1 TO ON.
           IF SW1-ON AND NOT SW1-OFF DISPLAY "L3 ON" ELSE
              DISPLAY "L3 BAD".
           SET SW1 TO OFF.
           IF SW1-OFF AND NOT SW1-ON DISPLAY "L4 OFF" ELSE
              DISPLAY "L4 BAD".
           STOP RUN.
