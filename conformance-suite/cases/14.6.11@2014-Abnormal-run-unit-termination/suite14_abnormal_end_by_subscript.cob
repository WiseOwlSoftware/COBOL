      *>--- conformance-case
      *> id: suite14_abnormal_end_by_subscript
      *> rules: [2014-GR-14.6.11-p1, 2002-GR-14.5.11-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2014:14.6.11 p1: "When abnormal run unit termination occurs,
      *> the runtime system attempts to perform the operations of
      *> normal termination as specified in 14.6.10, Normal run unit
      *> termination."
      *> The subscript 5 of a table of three raises the fatal exception
      *> condition EC-BOUND-SUBSCRIPT, for which checking is on. No
      *> declarative applies to it in S14ABNDS or its caller, so the
      *> run unit is terminated abnormally (§2014:14.6.12.1.2). A file
      *> and 20 characters of allocated storage are still in use then,
      *> for the operations of normal termination. What a program can
      *> show is that the run unit has ended there: neither the called
      *> nor the calling program goes on, and what was displayed before
      *> is not lost. Which operations are possible is the
      *> implementor's circumstance, and is not shown.
        >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ABNDM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           CALL "S14ABNDS"
           DISPLAY "CALLER GOES ON"
           STOP RUN.
       END PROGRAM S14ABNDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ABNDS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s14abnd.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(5).
       WORKING-STORAGE SECTION.
       01  TBL.
           05  T PIC X OCCURS 3 TIMES.
       01  N PIC 9 VALUE 5.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "RECRD" TO FR
           WRITE FR
           ALLOCATE 20 CHARACTERS RETURNING P
           DISPLAY "BEFORE"
           MOVE "A" TO T (N)
           DISPLAY "AFTER"
           EXIT PROGRAM.
       END PROGRAM S14ABNDS.
