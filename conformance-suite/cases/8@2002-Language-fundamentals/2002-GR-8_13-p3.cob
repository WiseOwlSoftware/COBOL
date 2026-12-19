      *>--- conformance-case
      *> id: 2002-GR-8_13-p3
      *> rules: [2002-GR-8.13-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.13 p3 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Valid prototype and definition with the same signature give
      *> ADDONE(41) = 42. The test DISPLAYs Y, an unedited PIC 9(4)
      *> item, against the portability rules; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * PROTOTYPE OF ADDONE: GIVES THE SIGNATURE
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADDONE IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
       END FUNCTION ADDONE.
      * MAIN PROGRAM INVOKING ADDONE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADDONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 41.
       01 Y PIC 9(4) VALUE 0.
       01 E PIC Z(3)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ADDONE(X) TO Y
           MOVE Y TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM MAINP.
      * DEFINITION OF ADDONE: SAME SIGNATURE
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADDONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N + 1
           GOBACK.
       END FUNCTION ADDONE.
