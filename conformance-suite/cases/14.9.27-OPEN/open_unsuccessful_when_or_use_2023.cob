      *>--- conformance-case
      *> id: open_unsuccessful_when_or_use_2023
      *> rules: [GR-14.9.27.4-25, GR-14.9.28.4-18]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-46, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.4 GR25 on an unsuccessful OPEN statement: "the
      *> file is not affected", a) the I-O status is set, b) if it is
      *> enabled the level-3 exception condition is set to exist, c)
      *> in an exception-checking PERFORM statement with an
      *> applicable WHEN phrase "No applicable USE declarative is
      *> executed", d) otherwise the applicable USE procedure is.
      *> FA has the file open with sharing with no other. The OPEN
      *> OUTPUT of FB is refused with 61, whose condition
      *> EC-I-O-FILE-SHARING is not fatal: once with the USE
      *> procedure, once with the WHEN phrase. The record of FA is
      *> still in the file afterwards.
      *> The last PERFORM has a WHEN phrase that does not apply, of
      *> another condition: d) holds and the USE procedure is executed.
      *> A compiler that never executes it for a statement of
      *> imperative-statement-1 displays nothing there.
       >>TURN EC-I-O-FILE-SHARING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNUNSU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "opnunsu.dat" SHARING WITH NO OTHER.
           SELECT FB ASSIGN TO "opnunsu.dat" SHARING WITH NO OTHER
               FILE STATUS IS SB.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 FA-R PIC X(3).
       FD FB.
       01 FB-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 SB PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FB.
       D-1-P.
           DISPLAY "USE " SB
           IF FUNCTION EXCEPTION-STATUS = "EC-I-O-FILE-SHARING"
               DISPLAY "CONDITION EXISTS"
           ELSE
               DISPLAY "CONDITION IS WRONG"
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT FA
           MOVE "ONE" TO FA-R
           WRITE FA-R
           CLOSE FA
           OPEN INPUT FA
           OPEN OUTPUT FB
           DISPLAY "AFTER THE FIRST"
           MOVE "??" TO SB
           PERFORM
               OPEN OUTPUT FB
           WHEN EC-I-O-FILE-SHARING
               DISPLAY "WHEN " SB
           END-PERFORM
           MOVE "??" TO SB
           PERFORM
               OPEN OUTPUT FB
           WHEN EC-SIZE
               DISPLAY "WRONG WHEN " SB
           END-PERFORM
           CLOSE FA
           OPEN INPUT FB
           READ FB
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY "RECORD " FB-R
           END-READ
           CLOSE FB
           STOP RUN.
