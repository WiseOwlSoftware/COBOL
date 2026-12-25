      *>--- conformance-case
      *> id: pb7917_call_returning_one_side_checked
      *> rules: [SR-14.8.3.1-p1, GR-14.9.4.4-3, GR-14.8.1-p2,
      *>    GR-14.6.13.1.6-T13.101, 2014-GR-14.6.12.1.5-T14.76,
      *>    2002-GR-14.5.12.1.5-T14.65]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> kb/Work PB7917. "A returning item shall be specified in the
      *> activating statement if and only if a returning item is
      *> specified in the procedure division header of the activated
      *> element" (§2023:14.8.3.1, §2014:14.8.2, §2002:14.7.2). Where
      *> the two disagree and checking for it is enabled in both the
      *> called program and the calling runtime element, the
      *> EC-PROGRAM-ARG-MISMATCH exception condition is set to exist
      *> and the program is not called (§2023:14.9.4.4 GR3d,
      *> §2014:14.9.4.3 GR3d, §2002:14.8.4.3 GR3d).
      *> Six calls disagree: by the name in an identifier (1, 2), by a
      *> literal (3, 4) and through a program-pointer (5, 6), the odd
      *> ones with RETURNING in the CALL alone, the even ones with it
      *> in the header alone. Each takes ON EXCEPTION, R keeps its
      *> value and no line of the called program appears.
      *> The last four are the control: both sides agree, so the
      *> program runs and R holds what it returned, if anything.
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7917C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(4).
       01 NM PIC X(12).
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "PB7917CNO" TO NM
           MOVE "rrrr" TO R
           CALL NM RETURNING R
             ON EXCEPTION
               DISPLAY "1 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "1 " R " CALLED"
           END-CALL
           MOVE "PB7917CYES" TO NM
           MOVE "rrrr" TO R
           CALL NM
             ON EXCEPTION
               DISPLAY "2 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "2 " R " CALLED"
           END-CALL
           MOVE "rrrr" TO R
           CALL "PB7917CNO" RETURNING R
             ON EXCEPTION
               DISPLAY "3 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "3 " R " CALLED"
           END-CALL
           MOVE "rrrr" TO R
           CALL "PB7917CYES"
             ON EXCEPTION
               DISPLAY "4 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "4 " R " CALLED"
           END-CALL
           SET PP TO ADDRESS OF PROGRAM "PB7917CNO"
           MOVE "rrrr" TO R
           CALL PP RETURNING R
             ON EXCEPTION
               DISPLAY "5 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "5 " R " CALLED"
           END-CALL
           SET PP TO ADDRESS OF PROGRAM "PB7917CYES"
           MOVE "rrrr" TO R
           CALL PP
             ON EXCEPTION
               DISPLAY "6 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "6 " R " CALLED"
           END-CALL
           MOVE "rrrr" TO R
           CALL NM RETURNING R
             ON EXCEPTION
               DISPLAY "7 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "7 " R " CALLED"
           END-CALL
           MOVE "rrrr" TO R
           CALL PP RETURNING R
             ON EXCEPTION
               DISPLAY "8 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "8 " R " CALLED"
           END-CALL
           MOVE "rrrr" TO R
           CALL "PB7917CYES" RETURNING R
             ON EXCEPTION
               DISPLAY "9 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "9 " R " CALLED"
           END-CALL
           MOVE "rrrr" TO R
           CALL "PB7917CNO"
             ON EXCEPTION
               DISPLAY "0 " R " "
                 FUNCTION EXCEPTION-STATUS (1:23)
             NOT ON EXCEPTION DISPLAY "0 " R " CALLED"
           END-CALL
           STOP RUN.
       END PROGRAM PB7917C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7917CNO.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN NO"
           GOBACK.
       END PROGRAM PB7917CNO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7917CYES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           DISPLAY "IN YES"
           MOVE "zzzz" TO L
           GOBACK.
       END PROGRAM PB7917CYES.
