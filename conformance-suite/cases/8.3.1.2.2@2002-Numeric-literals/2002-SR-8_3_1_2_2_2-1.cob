      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-1
      *> rules: [2002-SR-8.3.1.2.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.2.2 SR1 (Numeric literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> program DISPLAYs the unedited numeric items N1 and N2, whose
      *> device form 14.9.11.4 GR1 leaves to the implementor; '25' for
      *> PIC 9V9 holding 2.5 is not required by the text; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC ZZ9.
       01 E2 PIC 9.9.
       PROCEDURE DIVISION.
           COMPUTE E1 = 1.5E2
           DISPLAY E1
           COMPUTE E2 = 25.0E-1
           DISPLAY E2
           STOP RUN.
