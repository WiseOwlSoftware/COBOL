      *>--- conformance-case
      *> id: dr3_units_of_one_word_by_literal
      *> rules: [SR-12.3.8.3-14, GR-12.3.8.4-10, DOC-A.1-163,
      *>    2014-SR-12.3.7.2-14, 2014-GR-12.3.7.3-10,
      *>    2002-SR-12.2.7.2-14, 2002-GR-12.2.7.3-10,
      *>    SR-12.3.8.3-10, GR-12.3.8.4-11,
      *>    2014-SR-12.3.7.2-10, 2014-GR-12.3.7.3-11,
      *>    2002-SR-12.2.7.2-10, 2002-GR-12.2.7.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8551. Two programs of one compilation group
      *> have one program-name and two functions one
      *> user-function-name, each with an externalized name of its
      *> own. §2023:8.4.6.3 (§2014:8.4.5.2, §2002:8.4.5.2) asks
      *> for unique names of the programs contained in one
      *> outermost program only, and §2023:8.4.6.7 states no
      *> uniqueness for user-function-names, so the group is
      *> legal. The word alone does not say which one a REPOSITORY
      *> specifier names, and determination D-R3
      *> (docs/conformance/3/D-R3.md) refuses such a specifier;
      *> the literal of its AS phrase says it: §2023:12.3.8.4 GR10
      *> and GR11 take the details of the one whose externalized
      *> name it is.
      *>
      *> DERIVATION.
      *>
      *>   PB, FB  D3TR1 names D3TPB and D3TFB.
      *>   PA, FA  D3TR2 names D3TPA and D3TFA by the same words.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3TM.
       PROCEDURE DIVISION.
           CALL "D3TR1"
           CALL "D3TR2"
           STOP RUN.
       END PROGRAM D3TM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3TP AS "D3TPA".
       PROCEDURE DIVISION.
           DISPLAY "PA"
           GOBACK.
       END PROGRAM D3TP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3TP AS "D3TPB".
       PROCEDURE DIVISION.
           DISPLAY "PB"
           GOBACK.
       END PROGRAM D3TP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. D3TF AS "D3TFA".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FA" TO R
           GOBACK.
       END FUNCTION D3TF.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. D3TF AS "D3TFB".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FB" TO R
           GOBACK.
       END FUNCTION D3TF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3TR1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM D3TP AS "D3TPB"
           FUNCTION D3TF AS "D3TFB".
       PROCEDURE DIVISION.
           CALL D3TP
           DISPLAY FUNCTION D3TF
           GOBACK.
       END PROGRAM D3TR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3TR2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM D3TP AS "D3TPA"
           FUNCTION D3TF AS "D3TFA".
       PROCEDURE DIVISION.
           CALL D3TP
           DISPLAY FUNCTION D3TF
           GOBACK.
       END PROGRAM D3TR2.
