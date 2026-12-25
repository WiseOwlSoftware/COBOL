      *>--- conformance-case
      *> id: exit_program_outside_the_range_of_a_global_declarative
      *> rules: [2002-GR-14.8.13.3-2, 2014-GR-14.9.13.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.13.3 GR2 (§2014:14.9.13.3 GR2): EC-FLOW-GLOBAL-EXIT is
      *> set to exist if an EXIT statement is executed "within the range of
      *> a declarative procedure whose USE statement contains the GLOBAL
      *> phrase and that USE statement is specified in the same function,
      *> method, or program" as the EXIT. Checking for it is on. Neither
      *> EXIT PROGRAM below has both:
      *> A: the EXIT PROGRAM is in a declarative procedure whose USE
      *>    statement has no GLOBAL phrase. The READ at the end of the empty
      *>    file (status 10) starts it, and control returns to the caller.
      *> B: the USE statement has GLOBAL, and its procedure calls C, whose
      *>    own EXIT PROGRAM returns to it. That USE statement is not in C.
      *> The condition is fatal (§2002:14.5.12.1), so a program that sets it
      *> to exist does not get to BACK FROM A or BACK FROM C.
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GFM.
       PROCEDURE DIVISION.
       M-P.
           CALL "A26GFA"
           DISPLAY "BACK FROM A"
           CALL "A26GFB"
           DISPLAY "BACK FROM B"
           GOBACK.
       END PROGRAM A26GFM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GFA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A26GFA.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D-1-P.
           DISPLAY "NOT GLOBAL " FS
           EXIT PROGRAM
           DISPLAY "NOT REACHED".
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT F CLOSE F OPEN INPUT F
           READ F
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM A26GFA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GFB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A26GFB.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-1-P.
           DISPLAY "GLOBAL " FS
           CALL "A26GFC"
           DISPLAY "BACK FROM C".
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT F CLOSE F OPEN INPUT F
           READ F
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM A26GFB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GFC.
       PROCEDURE DIVISION.
           DISPLAY "IN C".
           EXIT PROGRAM.
       END PROGRAM A26GFC.
