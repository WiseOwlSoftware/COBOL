      *>--- conformance-case
      *> id: omitted-condition-of-the-returning-item-control
      *> rules: [2002-SR-8.8.4.1.7.2-1, 2014-SR-8.8.4.1.7.2-1,
      *>    SR-8.8.4.8.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of omitted-condition-of-the-returning-item: the
      *> same program with the formal parameter A in the condition.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OMRETFC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC X(4).
       01  R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL A RETURNING R.
       F-P.
           MOVE "GONE" TO R
           IF A IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "GIVEN"
           END-IF
           GOBACK.
       END FUNCTION OMRETFC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMRETPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OMRETFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4).
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION OMRETFC (OMITTED) TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM OMRETPC.
