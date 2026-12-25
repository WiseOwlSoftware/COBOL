      *>--- conformance-case
      *> id: r85-no-qualifying-exception-declarative-none-executed
      *> rules: [1985-GR-X.5.5.4-1, 1985-GR-VII.4.6.4-1, 1985-GR-VIII.4.8.4-1, 1985-GR-IX.4.8.4-1, 1985-GR-XIII.4.8.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.5.4 GR1 b: the next declarative to be examined is one
      *> "in which the GLOBAL phrase is specified and which is within the
      *> program directly containing the program which was last
      *> examined"; c: "If no qualifying declarative is found, none is
      *> executed."
      *> F1 is a global file and no such file exists, so the OPEN
      *> statement of the contained program is unsuccessful. That program
      *> has no declarative, and the USE procedure for F1 in the program
      *> that contains it has no GLOBAL phrase: none qualifies. The
      *> statement after the OPEN is STOP RUN. What the run unit does
      *> after a critical status is the implementor's to define
      *> (§1985:VII.1.3.5); whether it ends there or goes on to the STOP
      *> RUN, no other line can come.
      *> Fails if the USE procedure without GLOBAL is executed for the
      *> statement of the contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KNA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "r7kna-absent.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 GLOBAL.
       01  R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D-1-1.
           DISPLAY "USE PROCEDURE WITHOUT GLOBAL".
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           DISPLAY "BEFORE THE OPEN STATEMENT".
           CALL "R7KNB".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KNB.
       PROCEDURE DIVISION.
       P-1.
           OPEN INPUT F1.
           STOP RUN.
       END PROGRAM R7KNB.
       END PROGRAM R7KNA.
