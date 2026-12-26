      *>--- conformance-case
      *> id: validity_range_alphabet_name_without_in
      *> rules: [2002-FMT-13.16.61.1, 2014-FMT-13.18.63.1,
      *>    FMT-13.18.63.2, 2002-GR-13.14.3-4, 2014-GR-13.16.3-4,
      *>    GR-13.16.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.2 (§2014:13.18.63.1, §2002:13.16.61.1), format
      *> 5: IN before alphabet-name-1 is an optional word. REV orders
      *> C, B, A, so B is in the range C to A and D is not; in the
      *> native sequence B is not in it either. Fails if the
      *> alphabet-name is refused without IN, or has no effect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLDNOIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A" "D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C1 PIC X VALUE "B".
           88  C1-OK VALUES "C" THRU "A" REV ARE VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C1-OK DISPLAY "B IS IN THE RANGE"
           ELSE DISPLAY "B IS NOT IN THE RANGE" END-IF
           MOVE "D" TO C1
           IF C1-OK DISPLAY "D IS IN THE RANGE"
           ELSE DISPLAY "D IS NOT IN THE RANGE" END-IF
           STOP RUN.
