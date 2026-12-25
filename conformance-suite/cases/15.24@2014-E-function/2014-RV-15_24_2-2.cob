      *>--- conformance-case
      *> id: 2014-RV-15_24_2-2
      *> rules: [2014-RV-15.24.2-2, 2014-GR-11.9.4.2-2,
      *>    2014-RV-15.4.1-p3, 2014-RV-15.6-T22.18, 2014-FMT-15.24.1]
      *> accept: [2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:15.24.2 RV2, corrected (Errata C1): under standard
      *> arithmetic the expression is
      *> (2 + 0.7182818284590452353602874713526).
      *> Less 2.71828182845904523536028747135 it leaves 2.6E-30, and
      *> times 1.0E+31 that is 26: the last two digits of the constant.
      *> The constant of standard-decimal arithmetic goes on after 352
      *> with 662, which is 353 in 32 digits: it gives 27.
      *> MOD is an integer function, and its argument and its value are
      *> standard intermediate data items too, "with a precision of 32
      *> decimal digits" (§2014:8.8.1.3.1.1): 10 ** 32 + 9 has 33
      *> digits, its last digit is lost, and the remainder of 10 is 0.
      *> Integers of any size, or 34 digits, give 9.
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ESTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC -9(9).9.
       01 B PIC 9(31) VALUE 1000000000000000000000000000000.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE D = (FUNCTION E - 2.71828182845904523536028747135)
               * 1.0E+31
           DISPLAY "REST=" D
           COMPUTE D = FUNCTION MOD (B * 100 + 9, 10)
           DISPLAY "MOD=" D
           STOP RUN.
