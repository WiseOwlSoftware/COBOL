      *>--- conformance-case
      *> id: pb8141_mod_rem_exact_native
      *> rules: [RV-15.64.4-1, RV-15.77.4-1, DOC-A.1-123]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8141, PB8142 - under native arithmetic MOD and REM
      *> are the exact remainder of the exact arguments (DOC-A.1-123,
      *> the implementor's method of §2023:8.8.1.3), the control of
      *> pb8141_mod_rem_expression_standard_decimal, whose arguments
      *> these are.
      *>   A B  10 ** 34 by 7: 4, 10 ** 34 being 4 modulo 7.
      *>   C D  34 nines by 2: 1.
      *>   E    MOD (- 10 ** 34, 7) is 3; F, REM is -4.
      *>   G    REM of 31 nines by 7E-18 is 2E-18, 0 in six places. The
      *>        two arguments at one scale need 49 digits, which no
      *>        128-bit integer holds.
      *>   H-J  4, -1 and 999.
      *>   K    G times 10 ** 18: 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8141N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(31) VALUE 9999999999999999999999999999999.
       01 V PIC 9V9(18) VALUE 0.000000000000000007.
       01 R PIC S9(6)V9(6).
       01 E PIC -(6)9.9(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION MOD (10 ** 34, 7).
           MOVE R TO E.
           DISPLAY "A " E.
           COMPUTE R = FUNCTION REM (10 ** 34, 7).
           MOVE R TO E.
           DISPLAY "B " E.
           COMPUTE R = FUNCTION MOD (N * 1000 + 999, 2).
           MOVE R TO E.
           DISPLAY "C " E.
           COMPUTE R = FUNCTION REM (N * 1000 + 999, 2).
           MOVE R TO E.
           DISPLAY "D " E.
           COMPUTE R = FUNCTION MOD (0 - 10 ** 34, 7).
           MOVE R TO E.
           DISPLAY "E " E.
           COMPUTE R = FUNCTION REM (0 - 10 ** 34, 7).
           MOVE R TO E.
           DISPLAY "F " E.
           COMPUTE R = FUNCTION REM (N, V).
           MOVE R TO E.
           DISPLAY "G " E.
           COMPUTE R = FUNCTION MOD (-11, 5).
           MOVE R TO E.
           DISPLAY "H " E.
           COMPUTE R = FUNCTION REM (-11, 5).
           MOVE R TO E.
           DISPLAY "I " E.
           COMPUTE R = FUNCTION MOD (N, 1000).
           MOVE R TO E.
           DISPLAY "J " E.
           COMPUTE R = FUNCTION REM (N, V) * 10 ** 18.
           MOVE R TO E.
           DISPLAY "K " E.
           STOP RUN.
