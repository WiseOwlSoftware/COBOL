      *>--- conformance-case
      *> id: 2014-GR-9_1_12-p5
      *> rules: [2014-GR-9.1.12-p5, 2002-GR-9.1.12-p5,
      *>    GR-9.1.13.1-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:9.1.12 p5 (§2002:9.1.12 p5): if EC-I-O-AT-END exists and
      *> the statement "is specified with an AT END or INVALID KEY
      *> phrase respectively, no USE procedure shall be executed", and
      *> otherwise "the exception condition that exists determines
      *> whether an applicable USE procedure shall be executed"
      *> (§2023:9.1.13.1 p5: "no other applicable exception processing
      *> statements shall be executed").
      *> The USE procedure is one of an exception-name, EC-I-O-AT-END.
      *> The file is empty, so each READ meets the end. The first has an
      *> AT END phrase: PHRASE 10 and no USE. The second has a NOT AT
      *> END phrase alone: the USE procedure runs, and control returns
      *> to the statement after the READ.
      *> Fails if the phrase keeps only a USE procedure of a file or an
      *> open mode from running.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PATEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pat.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS S
               .
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 RFX PIC X(4).
       WORKING-STORAGE SECTION.
       01 S PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END.
       D1P.
           DISPLAY "USE " S.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
               AT END DISPLAY "PHRASE " S
               NOT AT END DISPLAY "NOT"
           END-READ
           CLOSE F
           OPEN INPUT F
           READ F
               NOT AT END DISPLAY "NOT"
           END-READ
           DISPLAY "AFTER " S
           CLOSE F
           STOP RUN.
