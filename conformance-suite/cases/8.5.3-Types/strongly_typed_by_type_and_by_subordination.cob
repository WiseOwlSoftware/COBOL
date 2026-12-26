      *>--- conformance-case
      *> id: strongly_typed_by_type_and_by_subordination
      *> rules: [GR-8.5.3.1-p3, GR-8.5.3.1-p5, 2002-GR-8.5.3-p6,
      *>    2014-GR-8.5.3-p6, GR-8.5.3.1-p6, 2002-GR-8.5.3-p5,
      *>    2014-GR-8.5.3-p5, 2002-SR-13.16.58.2-13,
      *>    2014-SR-13.18.60.2-14, SR-13.18.60.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1: a group is strongly typed when its TYPE clause
      *> references a declaration with STRONG, and when it is
      *> subordinate to such a group. Two items are of the same type
      *> when their TYPE clauses reference equivalent declarations, or
      *> when they are subordinate items at the same position and of
      *> the same length in equivalent declarations.
      *> A and B are typed by the clause, SG OF A and SG OF B by
      *> subordination; S-B of the other program has the equivalent
      *> declaration, with other names for the subordinate items. A
      *> group that is not strongly typed cannot hold a pointer
      *> (§2023:13.18.60.3 SR14), and two strongly-typed groups are
      *> compared for equality item by item (§2023:8.8.4.2.12), so each
      *> relation here needs two groups of one strong type, and each
      *> MOVE too (§2023:14.9.25.3 SR2).
      *> Lines 1 and 2: another character; 3 and 4: after the MOVE of
      *> the subordinate group; 5: another address; 6 to 8: in the
      *> other program.
      *> Fails if two items of the same type are taken for items of
      *> different types, or a pointer is refused in a group typed in
      *> one of the two ways. Fails if a subordinate item is left out of
      *> the comparison or of the MOVE. GR-8_5_3_1-p3 and
      *> suite14-move-alphanumeric-to-typed-group show what STRONG
      *> forbids to a group typed in each of the two ways.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BSTRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X.
       01  X2 PIC X.
       01  ST-T TYPEDEF STRONG.
           05  SG.
               10  SP USAGE POINTER.
               10  SX PIC X.
           05  SZ PIC X.
       01  A TYPE ST-T IS GLOBAL.
       01  B TYPE ST-T.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SP OF A SP OF B TO ADDRESS OF X1
           MOVE "a" TO SX OF A
           MOVE "b" TO SX OF B
           MOVE "z" TO SZ OF A SZ OF B
           IF A = B DISPLAY "1 EQUAL"
           ELSE DISPLAY "1 UNEQUAL" END-IF
           IF SG OF A = SG OF B DISPLAY "2 EQUAL"
           ELSE DISPLAY "2 UNEQUAL" END-IF
           MOVE SG OF A TO SG OF B
           IF A = B DISPLAY "3 EQUAL"
           ELSE DISPLAY "3 UNEQUAL" END-IF
           IF SG OF A = SG OF B DISPLAY "4 EQUAL"
           ELSE DISPLAY "4 UNEQUAL" END-IF
           SET SP OF B TO ADDRESS OF X2
           IF SG OF A = SG OF B DISPLAY "5 EQUAL"
           ELSE DISPLAY "5 UNEQUAL" END-IF
           CALL "C8BSTRS"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BSTRS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST-T TYPEDEF STRONG.
           05  TG.
               10  TP USAGE POINTER.
               10  TX PIC X.
           05  TZ PIC X.
       01  S-B TYPE ST-T.
       PROCEDURE DIVISION.
       SUB-P.
           SET TP OF S-B TO NULL
           MOVE "a" TO TX OF S-B
           MOVE "y" TO TZ OF S-B
           IF SG OF A = TG OF S-B DISPLAY "6 EQUAL"
           ELSE DISPLAY "6 UNEQUAL" END-IF
           SET TP OF S-B TO SP OF A
           IF SG OF A = TG OF S-B DISPLAY "7 EQUAL"
           ELSE DISPLAY "7 UNEQUAL" END-IF
           IF A = S-B DISPLAY "8 EQUAL"
           ELSE DISPLAY "8 UNEQUAL" END-IF
           GOBACK.
       END PROGRAM C8BSTRS.
       END PROGRAM C8BSTRG.
