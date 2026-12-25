      *>--- conformance-case
      *> id: 2014-GR-14_9_45_3-2-2
      *> rules: [2002-GR-14.8.45.3-2, 2014-GR-14.9.45.3-2,
      *>     GR-14.9.49.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.4 GR2, under ALL FORMATS: "During the execution of a
      *> USE procedure, if a statement raises an exception condition that
      *> would cause the execution of a USE procedure that had previously
      *> been activated and had not yet returned control to the activating
      *> entity, the EC-FLOW-USE exception condition is set to exist."
      *> Format 1, through a second USE procedure. The files are there
      *> and empty, so each READ statement sets the I-O status 10, which
      *> is not fatal: after a USE procedure control goes to the
      *> statement after the READ statement. The READ of F1 activates
      *> D1, the READ of F2 in D1 activates D2, and the READ of F3 in D2
      *> would activate D1, which has not returned. RESUME continues
      *> after that READ.
      *> Fails if D1 is entered a second time, or if only the innermost
      *> active procedure is looked at.
       >>TURN EC-FLOW-USE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2x-f1.dat" FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "g2x-f2.dat" FILE STATUS IS S2.
           SELECT F3 ASSIGN TO "g2x-f3.dat" FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S3 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1 F3.
       D1-P.
           DISPLAY "D1 IN"
           READ F2
           DISPLAY "D1 OUT".
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D2-P.
           DISPLAY "D2 IN"
           READ F3
           DISPLAY "D2 OUT".
       DF SECTION.
           USE AFTER EC EC-FLOW-USE.
       DF-P.
           DISPLAY "FLOW " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MM SECTION.
       M1.
           OPEN OUTPUT F1 F2 F3
           CLOSE F1 F2 F3
           OPEN INPUT F1 F2 F3
           READ F1
           DISPLAY "AFTER " S1 " " S2 " " S3
           CLOSE F1 F2 F3
           STOP RUN.
