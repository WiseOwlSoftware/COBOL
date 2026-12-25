      *>--- conformance-case
      *> id: suite02_length_before_reference_modification
      *> rules: [2002-GR-14.5.4-6, 2002-GR-14.5.12.1.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.5.4 item 6: the length of a variable-length data item is
      *> evaluated after the subscripts and before the reference
      *> modification, so the reference modifier is checked against the
      *> present length. With 5 occurrences G has 10 characters and G(1:7)
      *> is right; with 3 it has 6, and G(1:7) sets EC-BOUND-REF-MOD. A
      *> length taken at the maximum would find no fault.
      *> §2002:14.5.12.1.2 GR2: a USE statement that names "an
      *> exception-name of a higher level in the same hierarchy",
      *> EC-BOUND, is applicable; after it the run unit ends.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02LBRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 X PIC X(7).
       01 G.
          05 E PIC XX OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND.
       D1-P.
           IF FUNCTION EXCEPTION-STATUS = "EC-BOUND-REF-MOD"
               DISPLAY "REFERENCE MODIFIER BEYOND 6"
           ELSE
               DISPLAY "ANOTHER CONDITION"
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "ABCDEFGHIJ" TO G
           MOVE G (1:7) TO X
           DISPLAY "FIVE " X
           MOVE 3 TO N
           MOVE G (1:7) TO X
           DISPLAY "NOT REACHED"
           STOP RUN.
