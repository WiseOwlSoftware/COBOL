      *>--- conformance-case
      *> id: pb8312_sixteen_byte_argument_beside_a_function
      *> rules: [RV-15.64.4-1, RV-15.77.4-1, RV-15.88.4-1, RV-15.76.4-1,
      *>    DOC-A.1-123, DOC-A.1-208]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8312 - an unsigned COMP-5 item of 16 bytes holds
      *> values up to 2 ** 128 - 1 (DOC-A.1-208), past the signed
      *> 128-bit integer. U is that value, D is 7.5 and INTEGER (D)
      *> is 7. The function beside U, or around it, changes no value,
      *> and native arithmetic takes each exactly (DOC-A.1-123):
      *>   A  MOD (U, INTEGER (D)) and B  REM (U, INTEGER (D)) are 3,
      *>      since 2 ** 126 is 1 modulo 7 and 4 - 1 is 3
      *>      (§2023:15.64.4 RV1, §2023:15.77.4 RV1)
      *>   C  SUM (U, INTEGER (D)) less U is 7 (§2023:15.88.4 RV1)
      *>   D  U less RANGE (U, INTEGER (D)) is 7 (§2023:15.76.4 RV1)
      *>   E  MOD (INTEGER (U), 7) is 3: U is an integer
      *>   F  MOD (U, 7) is 3, the control
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8312.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U PIC 9(31) COMP-5.
       01 D PIC 9(3)V9 VALUE 7.5.
       01 R PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (U) TO U.
           COMPUTE R = FUNCTION MOD (U, FUNCTION INTEGER (D)).
           DISPLAY "A " R.
           COMPUTE R = FUNCTION REM (U, FUNCTION INTEGER (D)).
           DISPLAY "B " R.
           COMPUTE R = FUNCTION SUM (U, FUNCTION INTEGER (D))
             - FUNCTION MAX (U, 1).
           DISPLAY "C " R.
           COMPUTE R = FUNCTION MAX (U, 1)
             - FUNCTION RANGE (U, FUNCTION INTEGER (D)).
           DISPLAY "D " R.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (U), 7).
           DISPLAY "E " R.
           COMPUTE R = FUNCTION MOD (U, 7).
           DISPLAY "F " R.
           STOP RUN.
