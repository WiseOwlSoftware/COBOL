      *>--- conformance-case
      *> id: value_range_alphabet_name_without_in
      *> rules: [2002-FMT-13.16.61.1, 2014-FMT-13.18.63.1,
      *>    FMT-13.18.63.2]
      *> accept: {from: 2002}
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.2, format 3: IN before alphabet-name-1 is an
      *> optional word. REV orders C, B, A, so B is in the range C to A;
      *> in the native sequence it is not. Fails if the alphabet-name is
      *> refused without IN, or has no effect. The portability lint of
      *> the suite knows an alphabet by the word IN only, so the test is
      *> not cleared yet.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALNOIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A" "D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C1 PIC X VALUE "B".
           88  C1-ON VALUE "C" THRU "A" REV.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C1-ON DISPLAY "IN THE RANGE"
           ELSE DISPLAY "NOT IN THE RANGE" END-IF.
           STOP RUN.
