      *>--- conformance-case
      *> id: rv_argument_dependent_integer_types
      *> rules: [RV-15.76.1-T1.1, RV-15.83.1-T1.1,
      *>    RV-15.88.1-T1.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 15.76.1, 15.83.1, 15.88.1, 8.4.3.2.3 SR11:
      *> with integer arguments the function is an integer function and
      *> stands as an integer argument of MOD. Typed numeric it is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVADIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4).
       01 E PIC ZZZ9.
       01 N1 PIC 9 VALUE 1.
       01 N4 PIC S99 VALUE 14.
       01 I3 PIC S9(3).
       01 IP PIC 9P.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION MOD(FUNCTION RANGE(N1 N4 5) 10)
           MOVE R TO E
           DISPLAY "RANGE " E
           COMPUTE R = FUNCTION MOD(
             FUNCTION SMALLEST-ALGEBRAIC(I3) 7)
           MOVE R TO E
           DISPLAY "SMALLEST " E
           COMPUTE R = FUNCTION MOD(
             FUNCTION SMALLEST-ALGEBRAIC(IP) 7)
           MOVE R TO E
           DISPLAY "SMALLEST-P " E
           COMPUTE R = FUNCTION MOD(FUNCTION SUM(N1 N4) 10)
           MOVE R TO E
           DISPLAY "SUM " E
           STOP RUN.
