      *>--- conformance-case
      *> id: pb7956_same_type_through_any_declaration
      *> rules: [GR-8.5.3.1-p5, GR-8.8.4.2.12-p1, 2002-GR-8.5.3-p5,
      *>    2014-GR-8.5.3-p5, 2002-SR-13.16.55.2-6,
      *>    2014-SR-13.18.57.2-6, SR-13.18.57.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7956. "Two typed items are of the same type when: the
      *> items are described with TYPE clauses that reference equivalent
      *> type declarations; or the items are described as subordinate
      *> items in equivalent type declarations, starting at the same
      *> relative byte position and having the same length" (2002 and
      *> 2014 8.5.3, 2023 8.5.3.1). An item with a TYPE clause of its
      *> own inside another type declaration meets both descriptions, so
      *> either case may hold. A MOVE to a strongly-typed group and a
      *> relation between two need one type (2023 14.9.25.3 SR2,
      *> 8.8.4.2.3 SR1); a compiler that takes the nearest TYPE clause
      *> alone refuses legs 1, 2, 3, 5 and 8.
      *> GB is two levels below the type declaration OUT-T, which has
      *> the STRONG phrase, so its strong type is allowed (2023
      *> 13.18.57.3 SR6: "be subordinate to a type declaration that
      *> includes the STRONG phrase").
      *> OUT-T: GA and GB are at byte 0, 4 bytes long; IG too; GC is of
      *> type IN-T at byte 4.
      *> 1  GA to GB: subordinate items of OUT-T, one position.
      *> 2  GB to GA: the other direction.
      *> 3  GA = GB: the relation.
      *> 4  GB to GC: both described with TYPE IN-T, two positions.
      *> 5  IG OF GB to GA: IG is subordinate to IN-T and to OUT-T.
      *> 6  IG OF GC to IG OF GB: position 0 of IN-T, both.
      *> 7  R1 to R2: the whole records.
      *> 8  Two source elements whose OUT-T declarations are
      *>    equivalent, though the inner item has a TYPE clause in one
      *>    alone: no elementary item differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7956M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-T IS TYPEDEF STRONG.
           05  IG.
               10  IX PIC X(4).
       01  OUT-T IS TYPEDEF STRONG.
           05  GA.
               10  GB TYPE IN-T.
           05  GC TYPE IN-T.
       01  R1 TYPE OUT-T IS GLOBAL.
       01  R2 TYPE OUT-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO IX OF GB OF R1.
           MOVE "EFGH" TO IX OF GC OF R1.
           MOVE GA OF R1 TO GB OF R2.
           DISPLAY "1 " IX OF GB OF R2.
           MOVE "IJKL" TO IX OF GB OF R1.
           MOVE GB OF R1 TO GA OF R2.
           DISPLAY "2 " IX OF GB OF R2.
           IF GA OF R1 = GB OF R2 DISPLAY "3 EQUAL"
               ELSE DISPLAY "3 UNEQUAL".
           MOVE GB OF R1 TO GC OF R2.
           DISPLAY "4 " IX OF GC OF R2.
           MOVE "MNOP" TO IX OF GB OF R1.
           MOVE IG OF GB OF R1 TO GA OF R2.
           DISPLAY "5 " IX OF GB OF R2.
           MOVE IG OF GC OF R1 TO IG OF GB OF R2.
           DISPLAY "6 " IX OF GB OF R2.
           MOVE R1 TO R2.
           DISPLAY "7 " IX OF GB OF R2 IX OF GC OF R2.
           CALL "PB7956S".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7956S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OUT-T IS TYPEDEF STRONG.
           05  SA.
               10  SX PIC X(4).
           05  SC.
               10  SY PIC X(4).
       01  S1 TYPE OUT-T.
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE GB OF R1 TO SA OF S1.
           MOVE GC OF R1 TO SC OF S1.
           DISPLAY "8 " SX SY.
           GOBACK.
       END PROGRAM PB7956S.
       END PROGRAM PB7956M.
