      *>--- conformance-case
      *> id: substitute_anycase_with_first_or_last
      *> rules: [FMT-15.87.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:15.87.2: [ANYCASE] and [FIRST | LAST] are two brackets
      *> before argument-2 argument-3, so both may be written before
      *> one pair, and each has its effect (§2023:15.87.4 RV3). In AbA
      *> the letter a has two matches without regard to case and none
      *> with it.
      *> FIRST: the A at 1 alone is replaced: zbA
      *> LAST: the A at 3 alone is replaced: Abz
      *> Fails if ANYCASE is dropped beside the other keyword (AbA), or
      *> FIRST or LAST beside ANYCASE (zbz).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7SU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION SUBSTITUTE("AbA" ANYCASE FIRST "a" "z")
               TO R
           DISPLAY "FIRST " R
           MOVE FUNCTION SUBSTITUTE("AbA" ANYCASE LAST "a" "z")
               TO R
           DISPLAY "LAST  " R
           STOP RUN.
