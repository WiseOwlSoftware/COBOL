      *>--- conformance-case
      *> id: cobol_words_equate_function_name
      *> rules: [GR-7.3.10.4-2, SR-7.3.10.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR2: the content of literal-2 "may be used in
      *> any syntax requiring the use of the reserved word,
      *> context-sensitive word, or intrinsic function name that is the
      *> content of literal-1." MAX is the name of an intrinsic
      *> function; the synonym does not take the name itself away.
      *> Fails if LARGEST names no function, or if MAX no longer does.
       >>COBOL-WORDS EQUATE "MAX" WITH "LARGEST"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWEQFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01 R-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION LARGEST(3 7 5)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION MAX(3 2 5)
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
