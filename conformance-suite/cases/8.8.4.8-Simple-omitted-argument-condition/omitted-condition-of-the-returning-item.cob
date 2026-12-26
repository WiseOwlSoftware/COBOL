      *>--- conformance-case
      *> id: omitted-condition-of-the-returning-item
      *> rules: [2002-SR-8.8.4.1.7.2-1, 2014-SR-8.8.4.1.7.2-1,
      *>    SR-8.8.4.8.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: omitted-condition-of-the-returning-item-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.8.3 SR1 (§2014:8.8.4.1.7.2 SR1, §2002:8.8.4.1.7.2
      *> SR1): "Data-name-1 shall be a formal parameter defined in the
      *> source element in which this condition is specified." A formal
      *> parameter is a "data-name specified in the USING phrase of the
      *> procedure division header" (§2023:3.89). R stands in the
      *> RETURNING phrase of the same header. Fails if every name of
      *> the header is taken for a formal parameter.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OMRETF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC X(4).
       01  R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL A RETURNING R.
       F-P.
           MOVE "GONE" TO R
<<         IF R IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "GIVEN"
           END-IF
           GOBACK.
       END FUNCTION OMRETF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMRETP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OMRETF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4).
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION OMRETF (OMITTED) TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM OMRETP.
