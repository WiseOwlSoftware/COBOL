      *>--- conformance-case
      *> id: pb7802_omitted_formal_forwarded_to_function
      *> rules: [GR-8.4.3.2.4-8, 2014-GR-8.4.2.2.3-8,
      *>    GR-8.8.4.8.4-1, FMT-8.4.3.2.2, 2014-GR-8.8.4.1.7.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:8.4.3.2.4 GR8 (the same words at
      *> §2014:8.4.2.2.3 GR8): "If a parameter for which the
      *> omitted-argument condition is true is referenced in an
      *> activated function, except as an argument or in the
      *> omitted-argument condition, the EC-FUNCTION-ARG-OMITTED
      *> exception condition is set to exist". kb/Work PB7802.
      *>
      *> FN7802O is activated with OMITTED. Its reference to X as an
      *> argument of FN7802I sets no condition, and in FN7802I the
      *> parameter is omitted too (§2023:8.8.4.8.4 GR1c, "itself a
      *> formal parameter for which the omitted-argument condition is
      *> true"): FWD=OMIT. The MOVE of X is no argument, so the
      *> condition is set, the declarative names it, and RESUME AT
      *> NEXT STATEMENT goes on after the MOVE.
      *> The second activation has the argument, so the condition is
      *> not true for the parameter: FWD=GIVN, and the MOVE sets no
      *> condition. Fails if each reference to an OPTIONAL parameter
      *> raises it.
       >>TURN EC-FUNCTION-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FN7802I.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Y PIC X(4).
       01 R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL Y RETURNING R.
           IF Y IS OMITTED
               MOVE "OMIT" TO R
           ELSE
               MOVE "GIVN" TO R
           END-IF
           GOBACK.
       END FUNCTION FN7802I.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FN7802O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FN7802I.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(4).
       01 R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL X RETURNING R.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-ARG-OMITTED.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE FUNCTION FN7802I (X) TO R
           DISPLAY "FWD=" R
           MOVE X TO R
           DISPLAY "AFTER"
           GOBACK.
       END FUNCTION FN7802O.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7802M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FN7802O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 V PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           MOVE FUNCTION FN7802O (OMITTED) TO W
           MOVE FUNCTION FN7802O (V) TO W
           DISPLAY "W=" W
           STOP RUN.
       END PROGRAM PB7802M.
