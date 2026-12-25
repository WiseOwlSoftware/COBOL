      *>--- conformance-case
      *> id: strong14_function_ends_after_its_last_statement
      *> rules: [2014-GR-14.6.2.1.1-p2, 2002-GR-14.5.2.1.1-p2,
      *>    GR-14.6.2.2-p2, 2002-GR-14.5.3-p9, 2014-GR-14.6.3-p9,
      *>    GR-14.6.3-p9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.2.1.1 p2: an instance of a function "remains active
      *> until the execution of a GOBACK or STOP statement or an
      *> implicit or explicit function format of the EXIT statement".
      *> S14FEF has none of them: the end of its last paragraph is the
      *> implicit exit. It returns to the expression that activated it,
      *> once per activation. S14FEM's second paragraph runs after
      *> both, and S14FEF's own data starts anew in LOCAL-STORAGE each
      *> time, so the results are 1 and 1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S14FEF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 N-X REDEFINES N PIC X.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       F-1.
           ADD 1 TO N
           DISPLAY "FUNCTION " N-X.
       F-2.
           STRING "END" N-X DELIMITED BY SIZE INTO R.
       END FUNCTION S14FEF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S14FEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION S14FEF TO A
           DISPLAY "RESULT " A.
       NEXT-P.
           MOVE FUNCTION S14FEF TO B
           DISPLAY "RESULT " B
           STOP RUN.
       END PROGRAM S14FEM.
