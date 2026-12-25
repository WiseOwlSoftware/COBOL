      *>--- conformance-case
      *> id: set_index_amount_once
      *> rules: [GR-14.9.39.4-3, 2014-GR-14.9.35.3-3, FMT-14.9.39.2, 2014-GR-14.9.35.3-4]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> Fails if the amount is computed for each index, or if an amount
      *> that is no integer moves an index.
      *> §2023:14.9.39.4 GR3 (§2014:14.9.35.3 GR3): "The value of
      *> arithmetic-expression-2 is determined once at the beginning of
      *> the execution of the statement." SIAMTF counts its calls: 1
      *> moves I and J from 1 to 2, then 2 moves both to 4.
      *> "If arithmetic-expression-2 does not evaluate to an integer"
      *> EC-BOUND-SUBSCRIPT is set to exist "and the content of the
      *> receiving operand is unchanged": 1.5 up and 0.5 down leave both
      *> at 4.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SIAMTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CALLS PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION RETURNING N.
       P1.
           ADD 1 TO CALLS
           MOVE CALLS TO N
           GOBACK.
       END FUNCTION SIAMTF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIAMT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SIAMTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDEFG".
          05 E PIC X OCCURS 7 TIMES INDEXED BY I J.
       01 A PIC 9V9 VALUE 1.5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       U-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-P.
           SET I J TO 1
           SET I J UP BY SIAMTF
           DISPLAY E (I) E (J)
           SET I J UP BY SIAMTF
           DISPLAY E (I) E (J)
           SET I J UP BY A
           DISPLAY E (I) E (J)
           SET I J DOWN BY A - 1
           DISPLAY E (I) E (J)
           STOP RUN.
       END PROGRAM SIAMT.
