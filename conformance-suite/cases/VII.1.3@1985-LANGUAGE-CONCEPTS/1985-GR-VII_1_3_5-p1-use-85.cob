      *>--- conformance-case
      *> id: 1985-GR-VII_1_3_5-p1-use-85
      *> rules: [1985-GR-VII.1.3.5-p1, 1985-GR-VII.1.3.5-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "The I-O status is a two-character
      *> conceptual entity"
      *> §1985:VII.1.3.5 p5: "The following is a list of the values
      *> placed in the I-O status": each status shown (00, 10, 35) is
      *> the value that list gives the statement, and only one value
      *> applies to each.
      *> The I-O status is set by each OPEN, READ, WRITE and CLOSE
      *> before any USE procedure runs: 00, 10 and, for the absent
      *> file G, 35 shown inside its USE procedure.
      *> Sibling of the withdrawn 1985-GR-VII_1_3_5-p1 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P08IOSU.
      * 1985 VII.1.3.5 p1: the I-O status is set during the I-O
      * statement, before its AT END imperative statement and before
      * an applicable USE procedure, and the FILE STATUS item shows it.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P08F.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSF.
           SELECT G ASSIGN TO "P08NOFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSG.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  RECF PIC X(4).
       FD  G.
       01  RECG PIC X(4).
       WORKING-STORAGE SECTION.
       01  FSF PIC XX VALUE "XX".
       01  FSG PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       DECLARATIVES.
       GERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       GERR-1.
           DISPLAY "USE FSG=" FSG.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT F.
           DISPLAY "OPEN-OUT FSF=" FSF.
           MOVE "AAAA" TO RECF.
           WRITE RECF.
           DISPLAY "WRITE FSF=" FSF.
           CLOSE F.
           DISPLAY "CLOSE FSF=" FSF.
           OPEN INPUT F.
           READ F AT END DISPLAY "AT END 1 FSF=" FSF.
           DISPLAY "READ1 FSF=" FSF.
           READ F AT END DISPLAY "AT END 2 FSF=" FSF.
           CLOSE F.
           OPEN INPUT G.
           STOP RUN.
