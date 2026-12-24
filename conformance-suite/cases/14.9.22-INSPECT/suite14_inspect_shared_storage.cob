      *>--- conformance-case
      *> id: suite14_inspect_shared_storage
      *> rules: [GR-14.9.22.4-13, GR-14.9.22.4-18, GR-14.9.22.4-21,
      *>     2014-GR-14.9.21.3-13, 2014-GR-14.9.21.3-18,
      *>     2014-GR-14.9.21.3-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.22.4 GR13, GR18 and GR21 is the same rule in 2023.
      *> The overlapping statements have an undefined result, which is
      *> not shown; the program goes on. Fails if one ends the run or
      *> keeps later statements from their own result.
      *> An INSPECT statement one of whose operands occupies the same
      *> storage as another is a legal statement whose result is
      *> undefined (§1985:VI.6.18.4 GR13, GR16 and GR19; §2014:14.9.21.3
      *> GR13, GR18 and GR21; §2023:14.9.22.4 GR13, GR18 and GR21).
      *> The result is not shown. After each statement the program gives
      *> its items new values, and an ordinary INSPECT of the same items
      *> has the result its rules define: R gets XONE, T counts two N, C
      *> gets ZBBZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14INSH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R      PIC X(4) VALUE "ABAB".
       01  G.
           05  T  PIC 9    VALUE 0.
           05  D  PIC X(4) VALUE "1010".
       01  C      PIC X(4) VALUE "ABCA".
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT R REPLACING ALL R BY "QRST".
           MOVE "DONE" TO R.
           INSPECT R REPLACING ALL "D" BY "X".
           DISPLAY "R " R.
           INSPECT G TALLYING T FOR ALL "1".
           MOVE 0 TO T.
           MOVE "NONE" TO D.
           INSPECT D TALLYING T FOR ALL "N".
           IF T = 2
               DISPLAY "T TWO"
           ELSE
               DISPLAY "T WRONG".
           INSPECT C CONVERTING C TO "WXYZ".
           MOVE "ABBA" TO C.
           INSPECT C CONVERTING "A" TO "Z".
           DISPLAY "C " C.
           STOP RUN.
