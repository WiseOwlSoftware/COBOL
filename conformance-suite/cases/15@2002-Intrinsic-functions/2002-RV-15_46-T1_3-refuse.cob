      *>--- conformance-case
      *> id: 2002-RV-15_46-T1_3-refuse
      *> rules: [2002-RV-15.46-T1.3, 2002-SR-8.4.2.2.2-9,
      *>    2014-RV-15.6-T22.48, 2014-RV-15.54-T1.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.46 Table 1 row 3: LOWEST-ALGEBRAIC of an argument of
      *> type national is a numeric function, and §2002:8.4.2.2.2 SR9
      *> bars a numeric function where an integer operand is required
      *> "even though a particular reference of the numeric function
      *> might yield an integer value". A refusal: FACTORIAL's
      *> argument-1 shall be an integer (§2002:15.31.2 AR1), so the
      *> program below is refused at 2002, with COBOL1627, though
      *> LOWEST-ALGEBRAIC of E (PIC ZZ9 USAGE NATIONAL) is known at
      *> translation. A compiler that judges that value and accepts the
      *> program fails (kb/Work PB7653).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7653E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9 USAGE NATIONAL.
       01 R PIC 9(6).
       PROCEDURE DIVISION.
           COMPUTE R =
             FUNCTION FACTORIAL (FUNCTION LOWEST-ALGEBRAIC (E))
           DISPLAY R
           STOP RUN.
