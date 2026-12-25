      *>--- conformance-case
      *> id: omitted-for-the-first-of-two-parameters
      *> rules: [SR-8.4.3.2.3-9, 2014-SR-8.4.2.2.2-9,
      *>    2002-SR-8.4.2.2.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: omitted-for-the-first-of-two-parameters-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR9 (§2014:8.4.2.2.2 SR9, §2002:8.4.2.2.2 SR7):
      *> "If the word OMITTED is specified, the OPTIONAL phrase shall be
      *> specified for the corresponding formal parameter." The second
      *> parameter has the phrase, the first has not, and the marked
      *> line omits the first.
      *> Fails if a compiler accepts OMITTED when any parameter is
      *> optional.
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
       PROGRAM-ID. OMFIRST.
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
<<         MOVE FUNCTION OMFIRSTF (OMITTED W) TO T.
           DISPLAY T.
           STOP RUN.
       END PROGRAM OMFIRST.
