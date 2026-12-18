      *>--- conformance-case
      *> id: 2002-GR-8_13-p3
      *> rules: [2002-GR-8.13-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.13 p3 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which program behavior, if any, does the 2002 text tie
      *> to the repository's signature information being identical when
      *> taken from a prototype versus a definition? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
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
       01 Y PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION ADDONE(X) TO Y
           DISPLAY Y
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
