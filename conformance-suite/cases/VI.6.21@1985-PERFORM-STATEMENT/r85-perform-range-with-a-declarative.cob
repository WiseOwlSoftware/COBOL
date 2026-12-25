      *>--- conformance-case
      *> id: r85-perform-range-with-a-declarative
      *> rules: [1985-GR-VI.6.21.4-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR11: "The range includes all statements that
      *> are executed as the result of a transfer of control by CALL,
      *> EXIT, GO TO, and PERFORM statements in the range of the
      *> PERFORM statement, as well as all statements in declarative
      *> procedures that are executed as a result of the execution of
      *> statements in the range of the PERFORM statement."
      *> The READ statement of READ-P finds the end of the empty file
      *> and has no AT END phrase, so the USE procedure of the file is
      *> executed. Control comes back to the statement behind the READ
      *> and the range ends at the end of READ-P, not in the
      *> declarative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PFDE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p85pfde.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       U1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           PERFORM READ-P.
           DISPLAY "BACK".
           CLOSE F.
           STOP RUN.
       READ-P.
           READ F.
           DISPLAY "BEHIND THE READ".
       NEXT-P.
           DISPLAY "NEXT PARAGRAPH".
