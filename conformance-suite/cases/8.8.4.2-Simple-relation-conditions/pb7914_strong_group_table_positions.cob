      *>--- conformance-case
      *> id: pb7914_strong_group_table_positions
      *> rules: [GR-8.8.4.2.12-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The program collating sequence is STANDARD-1, so the order of the
      *> characters is not the implementor's.
      *> kb/Work PB7914. The comparison of
      *> pb7914_strong_group_dynamic_table wherever such a group may
      *> be: a group before an OCCURS DEPENDING table
      *> (§2023:13.18.38.4 GR8, §2014:13.18.38.3 GR8: only its current
      *> occurrences are part of the group), a subscripted
      *> strongly-typed group within a strong type, and the formal
      *> parameters and a LOCAL-STORAGE item of a method.
      *> 1: the dynamic tables are equal and the DEPENDING tables
      *> differ in their second occurrence. 2: a remaining element of
      *> spaces changes nothing. 3: a remaining element " A" is
      *> greater than spaces and is met before the DEPENDING table. 4:
      *> G3 is a copy of G1 (the MOVE gives it G1's elements). 5: rows
      *> 1 and 2 are both empty. 6: row 3 has an element. 7 and 8 are
      *> 3 and 4 within the method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7914B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES. ALPHABET ASCII-ORDER IS STANDARD-1.
       REPOSITORY.
           CLASS PB7914C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 CT PIC 9.
          05 D PIC X(2) OCCURS DYNAMIC FROM 0 TO 5.
          05 O PIC 9 OCCURS 0 TO 4 DEPENDING ON CT.
       01 G1 TYPE T.
       01 G2 TYPE T.
       01 G3 TYPE T.
       01 R TYPEDEF STRONG.
          05 RT PIC X(2) OCCURS DYNAMIC FROM 0 TO 5.
       01 S TYPEDEF STRONG.
          05 ROW TYPE R OCCURS 3.
       01 TB TYPE S.
       01 K PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           MOVE 2 TO CT OF G1 CT OF G2
           MOVE 1 TO O OF G1 (1) O OF G2 (1)
           MOVE 3 TO O OF G1 (2)
           MOVE 4 TO O OF G2 (2)
           MOVE "AB" TO D OF G1 (1) D OF G2 (1)
           IF G1 < G2 DISPLAY "1 LESS" ELSE DISPLAY "1 NO".
           MOVE SPACES TO D OF G1 (2)
           IF G1 < G2 DISPLAY "2 LESS" ELSE DISPLAY "2 NO".
           MOVE " A" TO D OF G1 (3)
           IF G1 > G2 DISPLAY "3 GREATER" ELSE DISPLAY "3 NO".
           MOVE G1 TO G3
           IF G3 = G1 DISPLAY "4 EQUAL" ELSE DISPLAY "4 NO".
           MOVE "QQ" TO RT OF ROW (3 1)
           IF ROW (1) = ROW (K) DISPLAY "5 EQUAL" ELSE DISPLAY "5 NO".
           ADD 1 TO K
           IF ROW (K) > ROW (1) DISPLAY "6 GREATER"
              ELSE DISPLAY "6 NO".
           INVOKE PB7914C "COMPARE-THEM" USING G1 G2
           STOP RUN.
       END PROGRAM PB7914B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB7914C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES. ALPHABET ASCII-ORDER IS STANDARD-1.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. COMPARE-THEM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LS TYPE T.
       LINKAGE SECTION.
       01 T TYPEDEF STRONG.
          05 CT PIC 9.
          05 D PIC X(2) OCCURS DYNAMIC FROM 0 TO 5.
          05 O PIC 9 OCCURS 0 TO 4 DEPENDING ON CT.
       01 L1 TYPE T.
       01 L2 TYPE T.
       PROCEDURE DIVISION USING L1 L2.
           IF L1 > L2 DISPLAY "7 GREATER" ELSE DISPLAY "7 NO".
           MOVE L1 TO LS
           IF LS = L1 DISPLAY "8 EQUAL" ELSE DISPLAY "8 NO".
           GOBACK.
       END METHOD COMPARE-THEM.
       END FACTORY.
       END CLASS PB7914C.
