      *>--- conformance-case
      *> id: without-debugging-mode-other-declaratives-work-85
      *> rules: [1985-GR-XV.2.1.3-2]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.2.1.3 GR2: without the WITH DEBUGGING MODE clause "any
      *> USE FOR DEBUGGING statements and all associated debugging
      *> sections are compiled as if they were comment lines". The rule
      *> names no other section of the declaratives: the error
      *> procedures of F1 and F2, each behind a debugging section, are
      *> compiled. A READ statement that ends its file and has no AT END
      *> phrase runs the procedure of the file, with the I-O status 10.
      *> Fails if the comment goes on to the end of the declaratives, or
      *> if the first debugging section alone is a comment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGOTHR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DBGOTHR1"
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "DBGOTHR2"
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       FD  F2.
       01  R2 PIC X.
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P1.
       D1-PARA.
           DISPLAY "DEBUG P1".
           MOVE NO-SUCH-ITEM TO S1.
       E1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       E1-PARA.
           DISPLAY "ERROR PROCEDURE OF F1 " S1.
       D2 SECTION.
           USE FOR DEBUGGING ON P2.
       D2-PARA.
           DISPLAY "DEBUG P2".
           MOVE NO-SUCH-ITEM TO S2.
       E2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       E2-PARA.
           DISPLAY "ERROR PROCEDURE OF F2 " S2.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           OPEN INPUT F1 F2.
           DISPLAY "READ F1".
           READ F1.
       P2.
           DISPLAY "READ F2".
           READ F2.
           CLOSE F1 F2.
           DISPLAY "DONE".
           STOP RUN.
