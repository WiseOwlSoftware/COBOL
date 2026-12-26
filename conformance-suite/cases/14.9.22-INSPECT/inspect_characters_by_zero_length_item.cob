      *>--- conformance-case
      *> id: inspect_characters_by_zero_length_item
      *> rules: [GR-14.9.22.4-15, 2014-GR-14.9.21.3-15]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.5, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.4 GR15 (§2014:14.9.21.3 GR15): "When the
      *> CHARACTERS phrase is used, the data item referenced by
      *> identifier-5 shall be one character in length. If it is not,
      *> the EC-RANGE-INSPECT-SIZE exception condition is set to
      *> exist".
      *> D is a dynamic-length elementary item. With one character the
      *> statement replaces every character of S: ****. With none its
      *> length is not one: the declarative runs and resumes at the
      *> next statement. The result of that INSPECT statement is
      *> undefined, so S is not displayed after it.
      *> Fails if only a length greater than one raises the condition,
      *> or if a dynamic-length item always does.
       >>TURN EC-RANGE-INSPECT-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPCZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4) VALUE "ABCD".
       01 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INSPECT-SIZE.
       SIZE-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "*" TO D
           INSPECT S REPLACING CHARACTERS BY D
           DISPLAY S
           MOVE "" TO D
           INSPECT S REPLACING CHARACTERS BY D
           DISPLAY "END"
           STOP RUN.
