      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XVI_3_2_2
      *> rules: [1985-FMT-XVI.3.2.2]
      *> accept: [85]
      *>---
      *> §1985:XVI.3.2.2 (SEGMENT-NUMBERS). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the confirmation pass (the redraft of a WEAK or
      *> WRONG record, whose filed defect was fixed; re-run to MATCH
      *> with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGTST.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 30.
       P1.
           PERFORM FIX-SEC.
           PERFORM FIX-SEC.
           PERFORM IND-SEC.
           PERFORM IND-SEC.
           EXIT PROGRAM.
       FIX-SEC SECTION 40.
       F1.
           GO TO F2.
       F2.
           DISPLAY "SEG 40 FIRST".
           ALTER F1 TO PROCEED TO F3.
           GO TO F4.
       F3.
           DISPLAY "SEG 40 ALTERED".
       F4.
           EXIT.
       IND-SEC SECTION 60.
       I1.
           GO TO I2.
       I2.
           DISPLAY "SEG 60 FIRST".
           ALTER I1 TO PROCEED TO I3.
           GO TO I4.
       I3.
           DISPLAY "SEG 60 ALTERED".
       I4.
           EXIT.
       END PROGRAM SEGTST.
      *>--- test
      *> id: pb5379-section-segment-number-three-digits
      *> rules: [1985-FMT-XVI.3.2.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5379 - §1985:III.2: "A segment-number may be
      *>   expressed either as a one or two digit number". SECTION 020
      *>   is three digits though its value is 20. Expected: COBOL6819
      *>   at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5379NS.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION 020.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5379-segment-number-two-digit-form
      *> rules: [1985-FMT-XVI.3.2.2]
      *> accept: [85]
      *>---
      *> §1985:III.2: "A segment-number may be expressed either as a one
      *> or two digit number". SEGMENT-LIMIT IS 09 and SECTION 07 are
      *> two-digit spellings and compile; the program prints its output.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5379OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ SEGMENT-LIMIT IS 09.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION 07.
       MAIN-PARA.
           DISPLAY "TWO DIGITS".
           EXIT PROGRAM.
       END PROGRAM PB5379OK.
      *>--- test
      *> id: pb5555-declarative-segment-number-three-digits
      *> rules: [1985-FMT-XVI.3.2.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5555 - §1985:III.2: "A segment-number may be
      *>   expressed either as a one or two digit number". The header
      *>   of the declarative section ERR-SEC is SECTION 020, which is
      *>   three digits though its value is 20, below the limit of 50
      *>   that §1985:XVI.3.2.3 SR3 sets for a declarative section, so
      *>   the form rule is the only one the header breaks. Pins the
      *>   declarative-section caller of the form check, beside
      *>   pb5379-section-segment-number-three-digits (an ordinary
      *>   section) and pb5379-segment-limit-three-digits (the
      *>   SEGMENT-LIMIT clause). Expected: COBOL6819 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5555DS.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION 020.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       ERR-PARA.
           EXIT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
