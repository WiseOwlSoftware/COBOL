      *>--- conformance-case
      *> id: ref_mod_length_past_the_end
      *> rules: [GR-8.4.3.3.4-5, 2014-GR-8.4.2.3.3-5,
      *>    2002-GR-8.4.2.3.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.3.4 GR5 c), §2014:8.4.2.3.3 GR5 c), §2002:8.4.2.3.3
      *> GR5 c): "The sum of leftmost-position and length minus the value
      *> one shall be less than or equal to the number of positions in
      *> the data item referenced by identifier-1." Otherwise the
      *> EC-BOUND-REF-MOD exception condition is set to exist.
      *> X has 4 positions. From position 2 a length of 3 ends at
      *> position 4, the last one: "bcd". A length of 4 would end at
      *> position 5: the declarative runs, and Y keeps its content.
      *> Leftmost-position and length are each within the item.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMPASTE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4) VALUE "abcd".
       01  I PIC 9 VALUE 3.
       01  Y PIC X(4) VALUE "????".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-P.
           DISPLAY "EC-BOUND-REF-MOD".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE X (2:I) TO Y.
           DISPLAY "3 [" Y "]".
           MOVE "????" TO Y.
           MOVE 4 TO I.
           MOVE X (2:I) TO Y.
           DISPLAY "4 [" Y "]".
           STOP RUN.
