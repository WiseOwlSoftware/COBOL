      *>--- conformance-case
      *> id: pb4305_declarative_sentence_before_first_paragraph_2002
      *> rules: [FMT-14.2.1, GR-14.4.2-p1, GR-14.4.3-p1,
      *>    2014-GR-14.4.2-p1, 2014-FMT-14.2.1, 2002-FMT-14.1.1,
      *>    2002-GR-14.3.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB4305 - §2023:14.2.1 Format 1 prints a declarative
      *> section as "section-name-1 SECTION. use-statement. [ sentence
      *> ] ... [ paragraph-name-1. [ sentence ] ... ] ...": sentences
      *> follow the USE statement with no paragraph-name before them.
      *> D1 holds the USE sentence and one more sentence, and no
      *> paragraph. The file F1 is made without a record, so the first
      *> READ statement meets the at end condition, status 10. It has
      *> no AT END phrase: the procedure for F1 runs, and control is
      *> then transferred to the end of the READ statement
      *> (§2023:14.9.30.4, §2014:14.9.29.3, §2002:14.8.29.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305DS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb4305ds.dat"
               FILE STATUS IS F1-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 F1-ST PIC XX VALUE "--".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
           DISPLAY "D1 " F1-ST.
       END DECLARATIVES.
       M1 SECTION.
       P1.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           DISPLAY "DONE".
           CLOSE F1.
           STOP RUN.
