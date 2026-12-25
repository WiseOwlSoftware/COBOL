      *>--- conformance-case
      *> id: omitted-for-the-first-of-two-parameters-control
      *> rules: [SR-8.4.3.2.3-9, 2014-SR-8.4.2.2.2-9,
      *>    2002-SR-8.4.2.2.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of omitted-for-the-first-of-two-parameters: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OMFIRSTF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(2).
       01 B PIC X(2).
       01 R PIC X(4).
       PROCEDURE DIVISION USING A OPTIONAL B RETURNING R.
           MOVE A TO R.
           IF B IS OMITTED
               MOVE "--" TO R (3:2)
           ELSE
               MOVE B TO R (3:2)
           END-IF.
           GOBACK.
       END FUNCTION OMFIRSTF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMFIRSTC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OMFIRSTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2) VALUE "OK".
       01 T PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION OMFIRSTF (W OMITTED) TO T.
           DISPLAY T.
           STOP RUN.
       END PROGRAM OMFIRSTC.
