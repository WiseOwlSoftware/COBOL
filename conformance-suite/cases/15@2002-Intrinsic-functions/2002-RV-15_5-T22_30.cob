      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_30
      *> rules: [2002-RV-15.5-T22.30]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 30 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(3) VALUE B"101".
       01 B2 PIC 1(8) VALUE B"00001010".
       01 N1 PIC 9(3).
       01 N2 PIC 9(3).
       01  N1-E PIC ZZ9.
       01  N2-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE N1 = FUNCTION INTEGER-OF-BOOLEAN(B1)
           COMPUTE N2 = FUNCTION INTEGER-OF-BOOLEAN(B2)
           MOVE N1 TO N1-E
           DISPLAY N1-E
           MOVE N2 TO N2-E
           DISPLAY N2-E
           STOP RUN.
