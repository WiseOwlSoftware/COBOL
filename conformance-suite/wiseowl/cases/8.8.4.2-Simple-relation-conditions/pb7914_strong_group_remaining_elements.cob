      *>--- conformance-case
      *> id: pb7914_strong_group_remaining_elements
      *> rules: [GR-8.8.4.2.12-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB7914; docs/conformance D-STRONG-TABLE-SPACES.
      *> §2023:14.6.9.3 (§2014:8.5.1.6.3.5.2) compares a remaining
      *> element of the larger table "with spaces", and the standard
      *> defines no comparison of a boolean, pointer or object item,
      *> or of a numeric item that is not an integer of usage display
      *> or national, with spaces. WiseOwl COBOL takes such an item as
      *> unequal to spaces, and as the greater where the relation is
      *> an order.
      *> Each pair of lines: both tables empty, then one element in
      *> one of them that holds the value nearest to spaces of its
      *> kind (B"00", a null pointer, a null object reference, -5, -5,
      *> index 1). 1 to 6 ask equality, 7 to 14 an order from both
      *> sides. The control, lines 15 and 16: a national element of
      *> spaces is equal to spaces, by §2023:8.8.4.2.9
      *> (§2014:8.8.4.1.1.8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7914D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B TYPEDEF STRONG.
          05 BE PIC 1(2) OCCURS DYNAMIC FROM 0 TO 5.
       01 B1 TYPE B.
       01 B2 TYPE B.
       01 P TYPEDEF STRONG.
          05 PE USAGE POINTER OCCURS DYNAMIC FROM 0 TO 5.
       01 P1 TYPE P.
       01 P2 TYPE P.
       01 O TYPEDEF STRONG.
          05 OE USAGE OBJECT REFERENCE OCCURS DYNAMIC FROM 0 TO 5.
       01 O1 TYPE O.
       01 O2 TYPE O.
       01 V TYPEDEF STRONG.
          05 VE PIC S9V9 PACKED-DECIMAL OCCURS DYNAMIC FROM 0 TO 5.
       01 V1 TYPE V.
       01 V2 TYPE V.
       01 F TYPEDEF STRONG.
          05 FE USAGE FLOAT-LONG OCCURS DYNAMIC FROM 0 TO 5.
       01 F1 TYPE F.
       01 F2 TYPE F.
       01 X TYPEDEF STRONG.
          05 XE USAGE INDEX OCCURS DYNAMIC FROM 0 TO 5.
       01 X1 TYPE X.
       01 X2 TYPE X.
       01 N TYPEDEF STRONG.
          05 NE PIC N(2) OCCURS DYNAMIC FROM 0 TO 5.
       01 N1 TYPE N.
       01 N2 TYPE N.
       01 TBL.
          05 TE PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
           IF B1 = B2 DISPLAY "1 EQUAL" ELSE DISPLAY "1 NO".
           MOVE B"00" TO BE OF B1 (1)
           IF B1 = B2 DISPLAY "2 NO" ELSE DISPLAY "2 UNEQUAL".
           IF P1 = P2 DISPLAY "3 EQUAL" ELSE DISPLAY "3 NO".
           SET PE OF P2 (1) TO NULL
           IF P1 = P2 DISPLAY "4 NO" ELSE DISPLAY "4 UNEQUAL".
           IF O1 = O2 DISPLAY "5 EQUAL" ELSE DISPLAY "5 NO".
           SET OE OF O1 (1) TO NULL
           IF O1 <> O2 DISPLAY "6 UNEQUAL" ELSE DISPLAY "6 NO".

           IF V1 = V2 DISPLAY "7 EQUAL" ELSE DISPLAY "7 NO".
           MOVE -5 TO VE OF V1 (1)
           IF V1 > V2 DISPLAY "8 GREATER" ELSE DISPLAY "8 NO".
           IF V2 < V1 DISPLAY "9 LESS" ELSE DISPLAY "9 NO".
           IF F1 = F2 DISPLAY "10 EQUAL" ELSE DISPLAY "10 NO".
           MOVE -5 TO FE OF F2 (1)
           IF F1 < F2 DISPLAY "11 LESS" ELSE DISPLAY "11 NO".
           IF F1 >= F2 DISPLAY "12 NO" ELSE DISPLAY "12 LESS".
           IF X1 = X2 DISPLAY "13 EQUAL" ELSE DISPLAY "13 NO".
           SET IX TO 1
           SET XE OF X1 (1) TO IX
           IF X1 > X2 DISPLAY "14 GREATER" ELSE DISPLAY "14 NO".

           IF N1 = N2 DISPLAY "15 EQUAL" ELSE DISPLAY "15 NO".
           MOVE SPACES TO NE OF N2 (1)
           IF N1 = N2 DISPLAY "16 EQUAL" ELSE DISPLAY "16 NO".
           STOP RUN.
