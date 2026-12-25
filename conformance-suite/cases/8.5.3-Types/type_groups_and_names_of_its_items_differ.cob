      *>--- conformance-case
      *> id: type_groups_and_names_of_its_items_differ
      *> rules: [GR-8.5.3.1-p6, 2014-GR-8.5.3-p6, 2002-GR-8.5.3-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.3, §2014:8.5.3, §2023:8.5.3.1: two type
      *> declarations are equivalent when they have the same type-name
      *> and "for each elementary item in one type declaration there
      *> is a corresponding elementary item in the other type
      *> declaration", at the same position, of the same length and
      *> with the same clauses. The rule names neither the data-names
      *> of the items nor the groups they stand in.
      *> T of the program has two elementary items at level 05; T of
      *> the program it contains has them in one group more and under
      *> other names. So the argument and the formal parameter are of
      *> one type and the CALL is legal.
      *> Fails if the declarations are compared entry by entry, with
      *> their groups, or if the items are matched by their names: the
      *> CALL is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYGRP0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC 9(3).
       01  X TYPE T.
       01  E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO A OF X
           MOVE 25 TO B OF X
           CALL "TYGRP1" AS NESTED USING X
           MOVE B OF X TO E
           DISPLAY A OF X E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYGRP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC ZZ9.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  G.
               10  R PIC X(3).
               10  Q PIC 9(3).
       01  P TYPE T.
       PROCEDURE DIVISION USING P.
       SUB-P.
           MOVE Q OF P TO E1
           DISPLAY R OF P E1
           MOVE "XYZ" TO R OF P
           MOVE 71 TO Q OF P
           GOBACK.
       END PROGRAM TYGRP1.
       END PROGRAM TYGRP0.
