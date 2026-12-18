      *>--- conformance-case
      *> id: 2002-SR-6_2_3-3
      *> rules: [2002-SR-6.2.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.3 SR3 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLANKS.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(3) VALUE "ABC".
                                                                        
       PROCEDURE DIVISION.
           DISPLAY "LINE ONE"

           DISPLAY "LINE"
                                    
               " TWO"

           DISPLAY W-X.
           STOP RUN.
