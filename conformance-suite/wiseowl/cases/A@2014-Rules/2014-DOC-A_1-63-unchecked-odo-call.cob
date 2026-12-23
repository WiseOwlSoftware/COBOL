      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-odo-call
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-ODO, a group with OCCURS 1 TO 4 DEPENDING ON as
      *>   an argument of CALL. BY REFERENCE it is the storage at its
      *>   largest size. BY CONTENT it has the size of the limited
      *>   count: 4 occurrences for 9, none for 0 and for -1, and the
      *>   parameter reads spaces after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63OC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S99 VALUE 4.
       01 TG.
          05 H PIC X.
          05 TE PIC X OCCURS 1 TO 4 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "hABCD" TO TG.
           MOVE 9 TO N.
           PERFORM CALLS.
           MOVE 0 TO N.
           PERFORM CALLS.
           MOVE -1 TO N.
           PERFORM CALLS.
           MOVE 2 TO N.
           PERFORM CALLS.
           STOP RUN.
       CALLS.
           DISPLAY N " CONTENT " WITH NO ADVANCING.
           CALL "D14A63OX" USING BY CONTENT TG.
           DISPLAY " REFERENCE " WITH NO ADVANCING.
           CALL "D14A63OX" USING BY REFERENCE TG.
           DISPLAY ".".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63OX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(5).
       PROCEDURE DIVISION USING A.
       MAIN-P.
           DISPLAY "[" A "]" WITH NO ADVANCING.
           GOBACK.
       END PROGRAM D14A63OX.
       END PROGRAM D14A63OC.
