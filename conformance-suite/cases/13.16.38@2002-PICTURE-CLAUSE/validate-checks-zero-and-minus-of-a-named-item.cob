      *>--- conformance-case
      *> id: validate-checks-zero-and-minus-of-a-named-item
      *> rules: [2002-GR-13.16.38.3-14, 2014-GR-13.18.40.3-14,
      *>    GR-13.18.40.4-15]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR14 (§2014:13.18.40.3 GR14, §2023:13.18.40.4
      *> GR15): the PICTURE clause takes effect in "the execution of a
      *> VALIDATE statement that refers directly or indirectly to the
      *> subject of the entry". Each statement here names the elementary
      *> item itself.
      *> A symbol 0 outside of floating insertion and zero suppression
      *> is checked to contain "the character zero", and a - that is a
      *> fixed insertion symbol "a valid sign character": - or a space.
      *> A character position with 5 where the symbol 0 stands, and a +
      *> where the symbol - stands, are errors on format (E), the others
      *> are not (.).
      *> A + that is a fixed insertion symbol gives + or -, never a
      *> space (table 9, Results of fixed insertion editing), so a - is
      *> no error there and a space is one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALZMI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z0 PIC 990.
       01  Z0-X REDEFINES Z0 PIC X(3).
       01  MI PIC -99.
       01  MI-X REDEFINES MI PIC X(3).
       01  PL PIC +99.
       01  PL-X REDEFINES PL PIC X(3).
       01  ST-Z PIC X
           VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR Z0
           VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT FOR Z0.
       01  ST-M PIC X
           VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR MI
           VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT FOR MI.
       01  ST-P PIC X
           VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR PL
           VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT FOR PL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "120" TO Z0-X
           PERFORM CHECK-Z
           MOVE "125" TO Z0-X
           PERFORM CHECK-Z
           MOVE "-12" TO MI-X
           PERFORM CHECK-M
           MOVE " 12" TO MI-X
           PERFORM CHECK-M
           MOVE "+12" TO MI-X
           PERFORM CHECK-M
           MOVE "+12" TO PL-X
           PERFORM CHECK-P
           MOVE "-12" TO PL-X
           PERFORM CHECK-P
           MOVE " 12" TO PL-X
           PERFORM CHECK-P
           STOP RUN.
       CHECK-Z.
           MOVE "?" TO ST-Z
           VALIDATE Z0
           DISPLAY "[" Z0-X "] " ST-Z.
       CHECK-M.
           MOVE "?" TO ST-M
           VALIDATE MI
           DISPLAY "[" MI-X "] " ST-M.
       CHECK-P.
           MOVE "?" TO ST-P
           VALIDATE PL
           DISPLAY "[" PL-X "] " ST-P.
