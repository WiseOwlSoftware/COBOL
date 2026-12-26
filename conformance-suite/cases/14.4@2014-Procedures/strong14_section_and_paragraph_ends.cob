      *>--- conformance-case
      *> id: strong14_section_and_paragraph_ends
      *> rules: [GR-14.4.2-p1, GR-14.4.3-p1, 2014-GR-14.4.1-p1,
      *>    2014-GR-14.4.2-p1, 2002-GR-14.3.1-p1, 2002-GR-14.3.2-p1,
      *>    2002-GR-14.5.3-1, 2014-GR-14.6.3-1, FMT-14.2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.4.2 p1 (§2014:14.4.1, §2002:14.3.1): a section ends "at
      *> the end of the procedure division or, in the declaratives portion
      *> of the procedure division, at the keywords END DECLARATIVES", and
      *> §2023:14.4.3 p1 (§2014:14.4.2, §2002:14.3.2) says the same of a
      *> paragraph.
      *> READ of the empty file runs F-ERR to its end, which is END
      *> DECLARATIVES; if it went on into MAIN-S, the lines after it would
      *> come twice. PERFORM of the last section and of the last paragraph
      *> ends at the end of the division and comes back.
      *> LAST-S has a sentence before its paragraph: "if the
      *> paragraph-name is omitted, one or more successive sentences
      *> following ... a section header" are a paragraph, which PERFORM
      *> LAST-S executes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SPEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S14SPE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-1.
           DISPLAY "DECLARATIVE 1".
       F-2.
           DISPLAY "DECLARATIVE 2".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "AFTER READ"
           CLOSE F
           PERFORM LAST-S
           DISPLAY "BACK FROM THE SECTION"
           PERFORM LAST-P
           DISPLAY "BACK FROM THE PARAGRAPH"
           STOP RUN.
       LAST-S SECTION.
           DISPLAY "UNNAMED PARAGRAPH".
       LAST-P.
           DISPLAY "LAST PARAGRAPH".
