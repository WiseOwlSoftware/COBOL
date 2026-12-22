      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-12
      *> rules: [2002-SR-12.2.6.2-12]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR12 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS CL-A IS "0" THROUGH "5"
           CLASS CL-B IS "0" THRU "5".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-RANGE   PIC X VALUE "3".
       01 OUT-RANGE  PIC X VALUE "7".
       01 CA PIC X VALUE "C".
       01 CB PIC X VALUE "B".
       PROCEDURE DIVISION.
           IF IN-RANGE IS CL-A DISPLAY "A-IN YES" ELSE DISPLAY "A-IN NO"
           END-IF
           IF IN-RANGE IS CL-B DISPLAY "B-IN YES" ELSE DISPLAY "B-IN NO"
           END-IF
           IF OUT-RANGE IS CL-A DISPLAY "A-OUT YES"
              ELSE DISPLAY "A-OUT NO" END-IF
           IF OUT-RANGE IS CL-B DISPLAY "B-OUT YES"
              ELSE DISPLAY "B-OUT NO" END-IF
           IF CA IS CL-A DISPLAY "C-A YES" ELSE DISPLAY "C-A NO" END-IF
           STOP RUN.
