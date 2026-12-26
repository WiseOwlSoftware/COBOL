      *>--- conformance-case
      *> id: 2002-RV-15_63-T1_2-2
      *> rules: [1989-RV-A.2.36.1-T1.2,
      *>    2002-RV-15.63-T1.2, 2014-RV-15.6-T22.65,
      *>    2014-RV-15.71-T1.2, RV-15.76.1-T1.2, RV-15.76.1-T1.1,
      *>    2014-RV-15.71-T1.1, 2002-RV-15.63-T1.1]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the types of the arguments decide the type of the
      *>    function, and a syntax rule of the function-identifier
      *>    refuses a numeric function where an integer is required"}
      *> control: 2002-RV-15_63-T1_2-2-control
      *>---
      *> RANGE with one integer argument and one that is not an integer
      *> is a function of type numeric: "Numeric (some arguments may be
      *> integer)" gives "Numeric" (§2023:15.76.1, the same in
      *> §2014:15.71, §2002:15.63). The argument of FACTORIAL
      *> shall be an integer, and "A numeric function shall not be
      *> specified where an integer operand is required"
      *> (§2023:8.4.3.2.3 SR11, §2014:8.4.2.2.2 SR11,
      *> §2002:8.4.2.2.2 SR9, §1989:A.2.3 GR2).
      *> The marked line has the integer literal 1
      *> before N, which is PIC 9V9. A compiler that takes the type of
      *> the function from its first argument, or from any integer
      *> argument, accepts the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T12RNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(4).
       01  R-E PIC ZZZ9.
       01  I PIC 9 VALUE 3.
       01  N PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO R.
<<         COMPUTE R = FUNCTION FACTORIAL(FUNCTION RANGE(1 N)).
           MOVE R TO R-E.
           DISPLAY R-E.
           IF N = 2.5 AND I = 3 DISPLAY "END".
           STOP RUN.
