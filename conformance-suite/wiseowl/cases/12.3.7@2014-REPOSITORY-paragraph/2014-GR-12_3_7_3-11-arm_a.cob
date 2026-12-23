      *>--- conformance-case
      *> id: 2014-GR-12_3_7_3-11-arm_a
      *> rules: [2014-GR-12.3.7.3-11]
      *> accept: [2014]
      *> files: [s021fa_lib.cbl]
      *> build: ["s021fa_lib.cbl > S021F", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.3 GR11 a): the details of S021F are taken
      *> from the function definition specified previously in the
      *> same compilation group, and those of the external
      *> repository are ignored. The library S021F, built first,
      *> takes an argument of another description and answers LIB;
      *> the one of this group answers GROUP. Fails if the external
      *> entry wins.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S021F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC X(5).
       PROCEDURE DIVISION USING N RETURNING R.
           MOVE "GROUP" TO R.
       END FUNCTION S021F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S021F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION S021F(W)
           STOP RUN.
       END PROGRAM S021M.
