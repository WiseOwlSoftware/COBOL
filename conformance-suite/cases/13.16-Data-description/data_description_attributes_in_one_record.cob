      *>--- conformance-case
      *> id: data_description_attributes_in_one_record
      *> rules: [FMT-13.16.2, 2014-FMT-13.16.1, 2002-FMT-13.14.1]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The clauses of format 1 that give an item its form
      *> (§2023:13.16.2; §2002:13.14.1 has the same ones): REDEFINES;
      *> BLANK WHEN ZERO; JUSTIFIED and JUST, with and without RIGHT;
      *> OCCURS; PICTURE; SIGN with LEADING and TRAILING, with and
      *> without SEPARATE CHARACTER, and without the words SIGN IS;
      *> SYNCHRONIZED and SYNC, alone, LEFT and RIGHT; USAGE; VALUE.
      *> The separate sign is a character of its own at the end that
      *> LEADING or TRAILING names, so X1 and X2 show it; N3 and N4
      *> have no separate sign and give their values. BZ is blank for
      *> zero and has its digits for 5. J1, J2 and J3 hold a shorter
      *> operand at the right.
      *> Fails if a form of a clause is refused, or if a clause is read
      *> over: X1 or X2 has no sign, BZ shows 000, a J item starts
      *> with its letters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDATTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  N1 PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER
               VALUE IS -123.
           05  X1 REDEFINES N1 PIC X(4).
           05  N2 PICTURE IS S9(3) TRAILING SEPARATE VALUE +456.
           05  X2 REDEFINES N2 PIC X(4).
           05  N3 PIC S9(3) SIGN LEADING VALUE -7.
           05  N4 PIC S9(3) SIGN IS TRAILING VALUE -8.
           05  BZ PIC 9(3) BLANK WHEN ZERO.
           05  J1 JUSTIFIED RIGHT PIC X(5).
           05  J2 JUST RIGHT PIC X(5).
           05  J3 PIC X(5) JUST.
           05  T1 OCCURS 2 TIMES PICTURE X(2).
           05  B1 PIC S9(4) USAGE IS BINARY SYNCHRONIZED LEFT.
           05  B2 PIC S9(4) COMP SYNC RIGHT.
           05  B3 PIC S9(4) BINARY SYNCHRONIZED.
           05  V1 VALUE "VAL" PIC X(3) USAGE DISPLAY.
       01  E PIC -(4)9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SEPARATE  [" X1 "] [" X2 "]".
           MOVE N3 TO E.
           DISPLAY "LEADING   " E.
           MOVE N4 TO E.
           DISPLAY "TRAILING  " E.
           MOVE 0 TO BZ.
           DISPLAY "ZERO      [" BZ "]".
           MOVE 5 TO BZ.
           DISPLAY "FIVE      [" BZ "]".
           MOVE "AB" TO J1 J2 J3.
           DISPLAY "JUSTIFIED [" J1 "] [" J2 "] [" J3 "]".
           MOVE "PQ" TO T1 (1).
           MOVE "RS" TO T1 (2).
           DISPLAY "OCCURS    " T1 (2) T1 (1).
           MOVE 1234 TO B1.
           MOVE -2345 TO B2.
           MOVE 3456 TO B3.
           MOVE B1 TO E.
           DISPLAY "LEFT      " E.
           MOVE B2 TO E.
           DISPLAY "RIGHT     " E.
           MOVE B3 TO E.
           DISPLAY "NEITHER   " E.
           DISPLAY "VALUE     " V1.
           STOP RUN.
