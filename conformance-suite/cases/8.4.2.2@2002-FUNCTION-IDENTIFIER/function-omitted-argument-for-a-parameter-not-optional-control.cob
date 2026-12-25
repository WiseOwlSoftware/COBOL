      *>--- conformance-case
      *> id: function-omitted-argument-for-a-parameter-not-optional-control
      *> rules: [2002-SR-8.4.2.2.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> function-omitted-argument-for-a-parameter-not-optional:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OMF1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 R PIC X.
       PROCEDURE DIVISION USING OPTIONAL A RETURNING R.
           MOVE "P" TO R.
           GOBACK.
       END FUNCTION OMF1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMM1-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OMF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION OMF1(OMITTED) TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM OMM1-C.
