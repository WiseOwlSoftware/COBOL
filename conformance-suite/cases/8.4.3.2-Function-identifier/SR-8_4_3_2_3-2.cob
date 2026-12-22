      *>--- conformance-case
      *> id: SR-8_4_3_2_3-2
      *> rules: [SR-8.4.3.2.3-2, 2014-SR-8.4.2.2.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.2.3 SR2 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNIDTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UPPER-CASE INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-TEXT PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
           DISPLAY UPPER-CASE (W-TEXT)
           DISPLAY FUNCTION UPPER-CASE ("def")
           DISPLAY FUNCTION LOWER-CASE ("XYZ")
           STOP RUN.
