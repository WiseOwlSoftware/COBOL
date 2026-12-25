      *>--- conformance-case
      *> id: pb7028_subscript_forms_85
      *> rules: [1985-FMT-IV.4.3.8.2.2, 1985-GR-IV.4.3.8.2.4-1,
      *>    1985-GR-IV.4.3.8.2.4-4, 1985-SR-IV.4.3.8.2.3-7,
      *>    1985-SR-IV.2.1.7-p1, 1985-FMT-IV.4.3.8.5.2, 1985-GR-IV.4.3.8.2.4-2,
      *>    1985-SR-IV.4.3.8.2.3-3]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: every alternative of the general format of
      *> subscripting (§1985:IV.4.3.8.2.2, with ALL from Amendment 1):
      *> an integer, a data-name, an index-name, each with or without
      *> "+ integer" or "- integer", ALL, and a list of several
      *> subscripts. General rules (cite.py: OK, §1985:IV.4.3.8.2.4
      *> GR1): "The first element of any given dimension of a table is
      *> referenced by an occurrence number of 1." and (GR4, cite.py:
      *> OK) "If integer-2 or integer-3 is specified, the value of the
      *> subscript is determined by incrementing by the value of
      *> integer-2 or integer-3 (when the operator + is used) or by
      *> decrementing by the value of integer-2 or integer-3 (when the
      *> operator - is used)"; §1985:IV.4.3.8.2.3 SR7 (cite.py: OK):
      *> "The subscript ALL may be used only when the subscripted
      *> identifier is used as a function argument".
      *> E1 is a table of five characters ABCDE (a REDEFINES of a
      *> VALUE item), CELL a two-dimensional table of the characters
      *> ABC / DEF (rows ROW, columns CELL), NE a table of three
      *> two-digit numbers 01 02 03. The data-name I holds 2 and J
      *> holds 1; the indexes IX, RX and CX hold 3, 1 and 3.
      *> Derivation: E1 (1) is A; E1 (I) is the second element B; E1
      *> (I + 1) the third C; E1 (I - 1) the first A; E1 (IX), the
      *> third element for index 3, is C; E1 (IX + 1) is D and E1 (IX
      *> - 1) is B. CELL (2 3) is the third element of the second row,
      *> F. CELL (I J + 1) is row 2, column 2: E. CELL (RX CX) is row
      *> 1, column 3: C. CELL (I - 1 CX - 1) is row 1, column 2: B.
      *> FUNCTION SUM (NE (ALL)) adds the three elements, 1 + 2 + 3 =
      *> 6, shown by the edited item ED (Z9: a space and 6); FUNCTION
      *> MAX (NE (ALL)) is 3.
      *> ROW has three characters: ROW (RX + 1) with RX at 1 is DEF, ROW
      *> (RX - 1) with RX at 2 is ABC. A compiler that holds an index as
      *> a displacement and adds the integer to it as it stands is right
      *> for elements of one character alone.
      *> How it can fail: a compiler that numbers the first element 0,
      *> mixes the order of the two subscripts, takes the plus or
      *> minus the wrong way, or evaluates ALL as one element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1-V PIC X(5) VALUE "ABCDE".
       01  E1-T REDEFINES E1-V.
           05  E1 PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  G2-V PIC X(6) VALUE "ABCDEF".
       01  G2 REDEFINES G2-V.
           05  ROW OCCURS 2 TIMES INDEXED BY RX.
               10  CELL PIC X OCCURS 3 TIMES INDEXED BY CX.
       01  NE-V PIC X(6) VALUE "010203".
       01  NE-T REDEFINES NE-V.
           05  NE PIC 99 OCCURS 3 TIMES.
       01  I PIC 9 VALUE 2.
       01  J PIC 9 VALUE 1.
       01  OUT1 PIC X.
       01  OUT3 PIC X(3).
       01  ED PIC Z9.
       01  NSUM PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3.
           SET RX TO 1.
           SET CX TO 3.
           MOVE E1 (1) TO OUT1.
           DISPLAY "A " OUT1.
           MOVE E1 (I) TO OUT1.
           DISPLAY "B " OUT1.
           MOVE E1 (I + 1) TO OUT1.
           DISPLAY "C " OUT1.
           MOVE E1 (I - 1) TO OUT1.
           DISPLAY "D " OUT1.
           MOVE E1 (IX) TO OUT1.
           DISPLAY "E " OUT1.
           MOVE E1 (IX + 1) TO OUT1.
           DISPLAY "F " OUT1.
           MOVE E1 (IX - 1) TO OUT1.
           DISPLAY "G " OUT1.
           MOVE CELL (2 3) TO OUT1.
           DISPLAY "H " OUT1.
           MOVE CELL (I J + 1) TO OUT1.
           DISPLAY "I " OUT1.
           MOVE CELL (RX CX) TO OUT1.
           DISPLAY "J " OUT1.
           MOVE CELL (I - 1 CX - 1) TO OUT1.
           DISPLAY "K " OUT1.
           COMPUTE NSUM = FUNCTION SUM (NE (ALL)).
           MOVE NSUM TO ED.
           DISPLAY "L " ED.
           COMPUTE NSUM = FUNCTION MAX (NE (ALL)).
           MOVE NSUM TO ED.
           DISPLAY "M " ED.
           SET RX TO 1.
           MOVE ROW (RX + 1) TO OUT3.
           DISPLAY "N " OUT3.
           SET RX TO 2.
           MOVE ROW (RX - 1) TO OUT3.
           DISPLAY "O " OUT3.
           STOP RUN.
