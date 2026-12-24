      *>--- conformance-case
      *> id: pb7896_content_entry_in_the_type
      *> rules: [SR-13.18.57.3-2, 2002-SR-13.16.55.2-2,
      *>    2014-SR-13.18.57.2-2, SR-13.18.49.3-2,
      *>    2002-SR-13.16.47.2-2, 2014-SR-13.18.49.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7896. The control of pb7896-content-entry-after-type
      *> and pb7896-content-entry-after-same-as: the level 88 entry
      *> stands in the type declaration, and after the item SAME AS
      *> names, and both clauses bring it with the description
      *> (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1).
      *> DERIVATION: A and B hold 5, which the entry names invalid; C
      *> holds 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7896C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA TYPEDEF PIC 9.
          88 VALUE 5 IS INVALID.
       01 REC.
          05 A TYPE TA.
          05 B SAME AS A.
          05 C TYPE TA.
       01 E1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A.
       01 E2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR B.
       01 E3 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A B
           MOVE 4 TO C
           VALIDATE REC
           DISPLAY "[" E1 E2 E3 "]"
           STOP RUN.
