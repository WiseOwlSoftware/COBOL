      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-VI_6_13_3-1
      *> rules: [1985-SR-VI.6.13.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.13.3 SR1 (THE EVALUATE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A PIC 9 VALUE 1.
       77  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           EVALUATE TRUE ALSO FALSE ALSO B
               WHEN A = 1 ALSO A = 2 ALSO 2
                   DISPLAY "MATCH"
               WHEN OTHER
                   DISPLAY "NO MATCH"
           END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM EVALT.
      *>--- test
      *> id: 1985-SR-VI_6_13_3-2
      *> rules: [1985-SR-VI.6.13.3-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.13.3 SR2 (THE EVALUATE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVSOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           EVALUATE A ALSO TRUE ALSO B
               WHEN 2 ALSO ANY ALSO ANY
                   DISPLAY "WRONG"
               WHEN 1 ALSO B = 2 ALSO ANY
                   DISPLAY "SET MATCHED"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE.
           EVALUATE A ALSO FALSE
               WHEN 1 ALSO B = 3
                   DISPLAY "FALSE OK"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM EVSOBJ.
      *>--- test
      *> id: pb5796_range_figurative_class_refused
      *> rules: [1985-SR-VI.6.13.3-4]
      *> portable: unverified
      *>---
      *> §1985:VI.6.13.3 SR4 (THE EVALUATE STATEMENT) - "Two operands
      *> connected by a THROUGH phrase must be of the same class."
      *>   cite.py --check "§1985:VI.6.13.3 SR4" "Two operands connected
      *>   by a THROUGH phrase must be of the same class" -> OK
      *> SPACE represents a character of the computer's character set
      *> (§1985:IV.4.2.2.2.3), so it is a nonnumeric literal, of
      *> category alphanumeric (§1985:IV.4.2.2.2.1.3 GR3); only ZERO also
      *> stands for the numeric value 0 (§1985:IV.4.2.2.2.3 (1)); SPACE THRU 9
      *> therefore joins an alphanumeric and a
      *> numeric operand. Leg: the one WHEN line; the program is
      *> otherwise legal, and pb5796_range_figurative_class_accepted
      *> is the same shape with legal operands and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5796R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       P1.
           EVALUATE N
               WHEN SPACE THRU 9
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE.
           STOP RUN.
      *>--- test
      *> id: pb5796_range_figurative_high_value_refused
      *> rules: [1985-SR-VI.6.13.3-4]
      *> portable: unverified
      *>---
      *> §1985:VI.6.13.3 SR4 - "Two operands connected by a THROUGH
      *> phrase must be of the same class." (cite.py --check OK.)
      *> HIGH-VALUE is a character, hence a nonnumeric literal of
      *> category alphanumeric (§1985:IV.4.2.2.2.3, IV.4.2.2.2.1.3
      *> GR3), so 1 THRU HIGH-VALUE joins a numeric and an
      *> alphanumeric operand: the figurative on the HIGH side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5796H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       P1.
           EVALUATE N
               WHEN 1 THRU HIGH-VALUE
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE.
           STOP RUN.
      *>--- test
      *> id: pb5796_range_figurative_class_accepted
      *> rules: [1985-SR-VI.6.13.3-4, SR-14.9.13.3-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.13.3 SR4 - "Two operands connected by a THROUGH
      *> phrase must be of the same class." (cite.py --check OK.)
      *> The legal twins of the refused ranges: ZERO also stands for the
      *> numeric value 0 (§1985:IV.4.2.2.2.3 (1)), so ZERO THRU
      *> 9 is numeric to numeric; SPACE THRU "Z" and SPACE THRU
      *> HIGH-VALUE are alphanumeric to alphanumeric. A screen that
      *> refused every figurative would fail each of the three.
      *> Expected: 7 is in ZERO THRU 9; "M" is in SPACE THRU "Z"; "M"
      *> is in SPACE THRU HIGH-VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5796A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 7.
       01  C PIC X VALUE "M".
       PROCEDURE DIVISION.
       P1.
           EVALUATE N
               WHEN ZERO THRU 9
                   DISPLAY "NUM IN"
               WHEN OTHER
                   DISPLAY "NUM OUT"
           END-EVALUATE.
           EVALUATE C
               WHEN SPACE THRU "Z"
                   DISPLAY "ALPHA IN"
               WHEN OTHER
                   DISPLAY "ALPHA OUT"
           END-EVALUATE.
           EVALUATE C
               WHEN SPACE THRU HIGH-VALUE
                   DISPLAY "HV IN"
               WHEN OTHER
                   DISPLAY "HV OUT"
           END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM PB5796A.
      *>--- test
      *> id: 1985-SR-VI_6_13_3-6
      *> rules: [1985-SR-VI.6.13.3-6]
      *> portable: unverified
      *>---
      *> §1985:VI.6.13.3 SR6 (THE EVALUATE STATEMENT). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL1634 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE WS-A WHEN TRUE
                   DISPLAY "YES"
               WHEN OTHER
                   DISPLAY "NO"
           END-EVALUATE.
           STOP RUN.
      *>--- test
      *> id: pb5481_literal_subject_literal_object_85
      *> rules: [1985-SR-VI.6.13.3-6]
      *> accept: [85]
      *>---
      *> kb/Work PB5481. §1985:VI.6.13.3 SR6 a: "Identifiers, literals,
      *> or arithmetic expressions appearing within a selection object
      *> must be valid operands for comparison to the corresponding
      *> operand in the set of selection subjects", and §1985:VI.6.13.4
      *> GR1 gives a literal subject and a literal object "the value
      *> and class of the specified literal". 1985 has no combination
      *> table, so a literal subject against a literal object is legal
      *> and the object is selected by value. From 2002 the same
      *> pairing is refused (cases/14.9.13-EVALUATE/
      *> pb5481_literal_subject_literal_object_2002). The expected
      *> lines follow the selection rule: equal values select the
      *> phrase, NOT inverts the test, OTHER takes the rest.
      *>   1 ZERO against 0         equal            -> SELECTED-1
      *>   2 5 against 5            equal            -> SELECTED-2
      *>   3 "A" against "A"        equal            -> SELECTED-3
      *>   4 5 against NOT 4        not equal, NOT   -> SELECTED-4
      *>   5 5 ALSO N3 against 5 ALSO 12, N3 = 12    -> SELECTED-5
      *>   6 5 against 6 then OTHER                  -> OTHER-6
      *>   7 5 against NOT 5 then OTHER              -> OTHER-7
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5481A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N3 PIC 99 VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE ZERO
               WHEN 0 DISPLAY "SELECTED-1"
               WHEN OTHER DISPLAY "OTHER-1"
           END-EVALUATE.
           EVALUATE 5
               WHEN 5 DISPLAY "SELECTED-2"
               WHEN OTHER DISPLAY "OTHER-2"
           END-EVALUATE.
           EVALUATE "A"
               WHEN "A" DISPLAY "SELECTED-3"
               WHEN OTHER DISPLAY "OTHER-3"
           END-EVALUATE.
           EVALUATE 5
               WHEN NOT 4 DISPLAY "SELECTED-4"
               WHEN OTHER DISPLAY "OTHER-4"
           END-EVALUATE.
           EVALUATE 5 ALSO N3
               WHEN 5 ALSO 12 DISPLAY "SELECTED-5"
               WHEN OTHER DISPLAY "OTHER-5"
           END-EVALUATE.
           EVALUATE 5
               WHEN 6 DISPLAY "SELECTED-6"
               WHEN OTHER DISPLAY "OTHER-6"
           END-EVALUATE.
           EVALUATE 5
               WHEN NOT 5 DISPLAY "SELECTED-7"
               WHEN OTHER DISPLAY "OTHER-7"
           END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM PB5481A.
