      *>--- conformance-case
      *> id: suite85_inspect_shared_storage
      *> rules: [1985-GR-VI.6.18.4-16, 1985-GR-VI.6.18.4-19]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> A REPLACING operand (§1985:VI.6.18.4 GR16) or a CONVERTING
      *> operand (GR19) that occupies the same storage area as the
      *> inspected item is legal, and the result is undefined.
      *> The result is not shown. After each statement the program gives
      *> the item a new value, and an ordinary INSPECT has the result its
      *> rules define: XONE and ZBBZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85INSH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R      PIC X(4) VALUE "ABAB".
       01  C      PIC X(4) VALUE "ABCA".
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT R REPLACING ALL R BY "QRST".
           MOVE "DONE" TO R.
           INSPECT R REPLACING ALL "D" BY "X".
           DISPLAY "R " R.
           INSPECT C CONVERTING C TO "WXYZ".
           MOVE "ABBA" TO C.
           INSPECT C CONVERTING "A" TO "Z".
           DISPLAY "C " C.
           STOP RUN.
