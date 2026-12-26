      *>--- conformance-case
      *> id: pb7890_type_copies_validation_clauses
      *> rules: [GR-13.18.57.4-1, 2002-GR-13.16.55.3-1,
      *>    2014-GR-13.18.57.3-1, SR-8.4.2.2.1-5, 2002-SR-8.4.1.1-5,
      *>    2014-SR-8.4.1.1-5, GR-13.18.62.4-5, SR-13.18.64.3-2,
      *>    2002-SR-13.14.2-13, SR-13.16.3-14, 2002-GR-13.16.60.3-2,
      *>    2014-GR-13.18.62.3-2, GR-13.18.62.4-2,
      *>    2002-SR-13.16.62.2-2, 2014-SR-13.18.64.2-2,
      *>    2014-SR-13.16.2-14, FMT-13.18.11.2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> kb/Work PB7890.
      *> §2023:13.18.57.4 GR1: "The effect of the TYPE clause is as
      *> though the data description identified by type-name-1 had been
      *> coded in place of the TYPE clause"; its list of excluded
      *> clauses names no validation clause. So each clause of the
      *> VALIDATE facility, and each content-validation entry (a level
      *> 88), acts in the subject as it does in an entry that writes
      *> it.
      *> §2023:8.4.2.2.1 SR5: a data-name in a clause of a data
      *> description entry takes the groups above both it and the
      *> subject as implicit qualifiers, so KD in the INVALID clause of
      *> V names the KD of the same copy.
      *> DERIVATION, one line per DISPLAY:
      *> - 1: R1 is "A20", R2 is "B20". INVALID WHEN KD = "A" AND V >
      *>  10 holds in R1 alone: [E][ ].
      *> - 2: C1 is "12" (CLASS NUMERIC holds), C2 is "1A" (it does
      *>  not), and C3 "77" is the value its 88 entry calls invalid: [
      *>  EE].
      *> - 3: P of W is present only when K of W is 1 (PRESENT WHEN):
      *>  "0X" is not processed, so its status is initialized; "1X" is
      *>  invalid on format: [ ] then [E].
      *> - 4: X "7" goes to TGT (2) by DESTINATION, then "Z", which is
      *>  invalid on format, sends its DEFAULT 5: 070 then 050.
      *> - 5: T holds a table with VARYING I and INVALID WHEN E (I) =
      *>  I: "143" is invalid at 1 and 3, "321" at 2: [E E][ E ].
      *> - 6: VALIDATE-STATUS clauses apply in the order specified, the
      *>  type's standing where the TYPE clause stands: A writes its
      *>  own first, so "O"; B writes it last, so the type's "T".
      *> Fails if a name in a clause of the type names the item of
      *> another copy instead of the one of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7890A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TV TYPEDEF.
          05 KD PIC X.
          05 V PIC 9(2) INVALID WHEN KD = "A" AND V > 10.
       01 R1 TYPE TV.
       01 R2 TYPE TV.
       01 S1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR V OF R1.
       01 S2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR V OF R2.
       01 TC TYPEDEF PIC X(2) CLASS NUMERIC.
          88 VALUE "77" IS INVALID.
       01 CR.
          05 C1 TYPE TC.
          05 C2 TYPE TC.
          05 C3 TYPE TC.
       01 CS.
          05 CS1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR C1.
          05 CS2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR C2.
          05 CS3 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR C3.
       01 TP TYPEDEF.
          05 K PIC 9.
          05 P PIC 9 PRESENT WHEN K = 1.
       01 W TYPE TP.
       01 WS PIC X VALIDATE-STATUS "E" WHEN ERROR FOR P.
       01 TD TYPEDEF PIC 9 DEFAULT 5 DESTINATION TGT (2).
       01 X TYPE TD.
       01 TGTS.
          05 TGT PIC 9 OCCURS 3 VALUE 0.
       01 TE TYPEDEF.
          05 E PIC 9 OCCURS 3 VARYING I INVALID WHEN E (I) = I.
       01 E1 TYPE TE.
       01 E2 TYPE TE.
       01 ES1.
          05 EA PIC X OCCURS 3
             VALIDATE-STATUS "E" WHEN ERROR FOR E OF E1.
       01 ES2.
          05 EB PIC X OCCURS 3
             VALIDATE-STATUS "E" WHEN ERROR FOR E OF E2.
       01 Z.
          05 ZN PIC 9.
       01 TS TYPEDEF PIC X VALIDATE-STATUS "T" WHEN ERROR FOR ZN.
       01 A VALIDATE-STATUS "O" WHEN ERROR FOR ZN TYPE TS.
       01 B TYPE TS VALIDATE-STATUS "O" WHEN ERROR FOR ZN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A20" TO R1
           MOVE "B20" TO R2
           VALIDATE R1 R2
           DISPLAY "1 [" S1 "][" S2 "]"
           MOVE "121A77" TO CR
           VALIDATE CR
           DISPLAY "2 [" CS "]"
           MOVE "0X" TO W
           VALIDATE W
           DISPLAY "3 [" WS "]"
           MOVE "1X" TO W
           VALIDATE W
           DISPLAY "3 [" WS "]"
           MOVE 7 TO X
           VALIDATE X
           DISPLAY "4 " TGTS
           MOVE "Z" TO X (1:1)
           VALIDATE X
           DISPLAY "4 " TGTS
           MOVE "143" TO E1
           MOVE "321" TO E2
           VALIDATE E1 E2
           DISPLAY "5 [" ES1 "][" ES2 "]"
           MOVE "X" TO Z
           VALIDATE Z
           DISPLAY "6 [" A "][" B "]"
           STOP RUN.
