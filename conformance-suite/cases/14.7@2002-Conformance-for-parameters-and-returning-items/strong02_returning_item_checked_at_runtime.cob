      *>--- conformance-case
      *> id: strong02_returning_item_checked_at_runtime
      *> rules: [2002-GR-14.7-p2, 2014-GR-14.8-p2]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.7, the same at §2014:14.8: "The conformance rules for
      *> parameters and returning items apply at runtime when an
      *> explicit reference is made to them from a general rule."
      *> §2002:14.8.4.3 GR3d (§2014:14.9.4.3 GR3d) makes it for the
      *> CALL statement: if a violation is detected,
      *> EC-PROGRAM-ARG-MISMATCH is set to exist and the program is not
      *> called.
      *> The returning item of S02RTRX has three characters. The first
      *> CALL returns it to an item of five, which does not conform,
      *> and the second to one of three. Fails if the first program is
      *> called: the line CALLED stands before the second heading.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RTRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R5 PIC X(5) VALUE "-----".
       01 R3 PIC X(3) VALUE "---".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIVE CHARACTERS"
           CALL "S02RTRX" RETURNING R5
               ON EXCEPTION DISPLAY FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "NO EXCEPTION"
           END-CALL
           DISPLAY R5
           DISPLAY "THREE CHARACTERS"
           CALL "S02RTRX" RETURNING R3
               ON EXCEPTION DISPLAY FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "NO EXCEPTION"
           END-CALL
           DISPLAY R3
           STOP RUN.
       END PROGRAM S02RTRT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RTRX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION RETURNING L.
       MAIN-P.
           DISPLAY "CALLED"
           MOVE "ABC" TO L
           GOBACK.
       END PROGRAM S02RTRX.
