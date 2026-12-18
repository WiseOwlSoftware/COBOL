      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-8
      *> rules: [2002-SR-12.2.6.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR8 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Which names does the implementor make available
      *> for switch-name-1, feature-name-1 and device-name-1, so that a
      *> SPECIAL-NAMES clause using one can be checked? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA
           CLASS HEXDIG IS "0" "1" "2" "3" "4" "5" "6" "7"
                           "8" "9" "A" "B" "C" "D" "E" "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC 9,99.
       01 W PIC X(4) VALUE "1F0A".
       01 V PIC X(4) VALUE "1G0A".
       PROCEDURE DIVISION.
           MOVE 1,25 TO E
           DISPLAY E
           IF W IS HEXDIG
               DISPLAY "HEX"
           ELSE
               DISPLAY "NOT HEX"
           END-IF
           IF V IS HEXDIG
               DISPLAY "HEX"
           ELSE
               DISPLAY "NOT HEX"
           END-IF
           STOP RUN.
