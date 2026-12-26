      *>--- conformance-case
      *> id: ref_mod_without_length_past_the_end
      *> rules: [GR-8.4.3.3.4-5, 2014-GR-8.4.2.3.3-5,
      *>    2002-GR-8.4.2.3.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.3.4 GR5 b (§2014:8.4.2.3.3 GR5 b, §2002:8.4.2.3.3
      *> GR5 b): "Evaluation of leftmost-position shall result in a
      *> positive nonzero integer less than or equal to the number of
      *> positions in the data item referenced by identifier-1."
      *> Otherwise the EC-BOUND-REF-MOD exception condition is set to
      *> exist, also where length is not specified.
      *> X has 6 positions. From position 6 to the end it is F, the
      *> last character. Position 7 is outside X: the declarative
      *> runs, and R keeps its content.
      *> Fails if the bound is tested only where a length is written:
      *> an empty part of X is moved, and R holds a space.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMNOLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(6) VALUE "ABCDEF".
       01  S PIC 9 VALUE 6.
       01  R PIC X VALUE "?".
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
           MOVE X (S:) TO R.
           DISPLAY "6 [" R "]".
           MOVE "?" TO R.
           MOVE 7 TO S.
           MOVE X (S:) TO R.
           DISPLAY "7 [" R "]".
           STOP RUN.
