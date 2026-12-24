      *>--- conformance-case
      *> id: pb7932_mod_rem_exact_native
      *> rules: [RV-15.64.4-1, RV-15.77.4-1, DOC-A.1-123]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: how native arithmetic forms 10 ** 34 is the
      *> implementor's (§2023:8.8.1.3), and so is its remainder.
      *> kb/Work PB7932 - under native arithmetic MOD and REM are the
      *> exact remainder of the exact arguments (DOC-A.1-123, the
      *> implementor's method of §2023:8.8.1.3), the control of the
      *> STANDARD-DECIMAL cases, whose expression rounds.
      *>   A B  10 ** 34 by 7: 4, 10 ** 34 being 4 modulo 7.
      *>   C D  34 nines by 2: 1.
      *>   E    MOD (- 10 ** 34, 7) is 3; F, REM is -4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7932N.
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
           STOP RUN.
