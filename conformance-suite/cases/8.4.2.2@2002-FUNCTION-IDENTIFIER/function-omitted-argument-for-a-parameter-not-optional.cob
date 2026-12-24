      *>--- conformance-case
      *> id: function-omitted-argument-for-a-parameter-not-optional
      *> rules: [2002-SR-8.4.2.2.2-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: function-omitted-argument-for-a-parameter-not-optional-control
      *>---
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OMF1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 R PIC X.
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE "P" TO R.
           GOBACK.
       END FUNCTION OMF1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMM1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OMF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
<<         MOVE FUNCTION OMF1(OMITTED) TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM OMM1.
