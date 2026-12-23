      *>--- conformance-case
      *> id: pb7802_omitted_formal_to_intrinsic
      *> rules: [GR-8.4.3.2.4-8, 2014-GR-8.4.2.2.3-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> A determination of WiseOwl COBOL (D-OMITTED-INTRINSIC,
      *> docs/conformance/3/D-OMITTED-INTRINSIC.md; kb/Work PB7802).
      *> §2023:8.4.3.2.4 GR8 (§2014:8.4.2.2.3 GR8) sets no condition for
      *> an omitted parameter referenced "as an argument". For an
      *> argument of an intrinsic function no rule says what value the
      *> function then takes: it has no formal parameter that could be
      *> omitted (§2023:8.8.4.8.4 GR1c) and OMITTED may not be written
      *> for it (§2023:8.4.3.2.3 SR7). The result is undefined
      *> (§2023:4.4 GR2), and WiseOwl reports the reference by the
      *> condition of GR8 instead of taking a value for it.
       >>TURN EC-FUNCTION-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FN7802P.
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
           MOVE FUNCTION UPPER-CASE (X) TO R
           DISPLAY "AFTER"
           MOVE "DONE" TO R
           GOBACK.
       END FUNCTION FN7802P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7802N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FN7802P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION FN7802P (OMITTED) TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM PB7802N.
