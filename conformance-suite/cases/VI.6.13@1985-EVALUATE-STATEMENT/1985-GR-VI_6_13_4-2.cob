      *>--- conformance-case
      *> id: 1985-GR-VI_6_13_4-2
      *> rules: [1985-GR-VI.6.13.4-2, 1985-SR-IV.2.1.5-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.4 GR2 (THE EVALUATE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The second statement: GR2a1 compares "according to the rules
      *> for comparison", so the literal "AB" is extended with spaces
      *> to the size of C (§1985:VI.6.3.1.1.2) and is equal to it: W7.
      *> W8 shows if the two are compared as they stand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A PIC 9 VALUE 5.
       77  B PIC X VALUE "Q".
       77  C PIC X(4) VALUE "AB".
       PROCEDURE DIVISION.
       P1.
           EVALUATE A ALSO B ALSO TRUE
             WHEN 1 THRU 4 ALSO ANY ALSO TRUE
               DISPLAY "W1"
             WHEN 3 THRU 6 ALSO "Q" ALSO A > 9
               DISPLAY "W2"
             WHEN 5 ALSO ANY ALSO A = 5
               DISPLAY "W3"
             WHEN 4 THRU 7 ALSO "Q" ALSO TRUE
               DISPLAY "W4"
             WHEN OTHER
               DISPLAY "W5"
           END-EVALUATE.
           EVALUATE C
             WHEN "A"
               DISPLAY "W6"
             WHEN "AB"
               DISPLAY "W7"
             WHEN OTHER
               DISPLAY "W8"
           END-EVALUATE.
           STOP RUN.
