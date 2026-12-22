      *>--- conformance-case
      *> id: pb7917_call_returning_one_side_unchecked_calling
      *> rules: [SR-14.8.3.1-p1, GR-14.9.4.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: what an unchecked violation does is undefined
      *> (§2023:14.6.13.1.3 GR8); WiseOwl COBOL's determination is
      *> docs/conformance/4/RETURNING-MISMATCH.md.
      *> kb/Work PB7917. EC-PROGRAM-ARG-MISMATCH is set to exist "if
      *> checking for it is enabled in both the activated program and
      *> activating runtime element" (§2023:14.9.4.4 GR3 d); the same
      *> condition in §2014:14.9.4.3 and §2002:14.8.4.3). Here it is
      *> enabled in each called program and disabled in
      *> the calling program, so no condition exists and
      *> each call proceeds: a CALL with RETURNING of a program that
      *> returns nothing leaves R as it was, and the value of a
      *> program called without RETURNING is not stored.
       >>TURN EC-PROGRAM CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7917G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(4).
       01 NM PIC X(12).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "PB7917GNO" TO NM
           MOVE "rrrr" TO R
           CALL NM RETURNING R
             ON EXCEPTION
               DISPLAY "1 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "1 " R " CALLED"
           END-CALL
           MOVE "PB7917GYES" TO NM
           MOVE "rrrr" TO R
           CALL NM
             ON EXCEPTION
               DISPLAY "2 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "2 " R " CALLED"
           END-CALL
           STOP RUN.
       END PROGRAM PB7917G.
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7917GNO.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN NO"
           GOBACK.
       END PROGRAM PB7917GNO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7917GYES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           DISPLAY "IN YES"
           MOVE "zzzz" TO L
           GOBACK.
       END PROGRAM PB7917GYES.
