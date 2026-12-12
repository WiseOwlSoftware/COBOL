      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6399-algebraic-float-edited-no-range-rule-2002
      *> rules: [2002-FMT-15.33.1, 2002-FMT-15.46.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB6399 - §2002:15.33.3 RV1 (cite.py --check: OK): "The value returned is equal to the positive
      *> algebraic value of greatest magnitude that may be represented in argument-1", with no condition on the
      *> entry, and COBOL-2002 has no IN-ARITHMETIC-RANGE test; LOWEST-ALGEBRAIC's §2002:15.46.3 RV1 returns
      *> "the lowest algebraic value that may be represented in argument-1". So a floating-point numeric-edited
      *> argument-1 whose extreme, +9.99 x 10**999, lies outside binary64 is legal at 2002 and the functions return the extremes the PICTURE describes: +9.99E+999
      *> and -9.99E+999, edited by the same PICTURE. From COBOL-2014 the entry is refused (§2014:15.39.3 RV1, the
      *> refusal pb66-algebraic-float-edited-range).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6399A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FE PIC +9.99E+999.
       01 D  PIC +9.99E+999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FE) TO D
           DISPLAY "H=" D
           MOVE FUNCTION LOWEST-ALGEBRAIC (FE) TO D
           DISPLAY "L=" D
           GOBACK.
       END PROGRAM PB6399A.
