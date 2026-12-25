      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-16
      *> rules: [2002-SR-14.8.47.2-16, 2002-GR-8.3.1.1.1.16-p1,
      *>    2002-FMT-14.8.47.1]
      *> accept: [2002, 2014]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR16: "When mnemonic-name-1 is specified, the
      *> name is associated with a feature-name specified by the
      *> implementor. Mnemonic-name-1 is defined in the SPECIAL-NAMES
      *> paragraph of the environment division."
      *> TOP-LINE is defined so, and stands in the BEFORE and in the
      *> AFTER form of the phrase. What the feature does to the page
      *> is the implementor's and is not shown; that the statements
      *> are accepted and each writes its record is.
      *> Fails if WRITE refuses the mnemonic-name of the feature, or
      *> if a WRITE of it is unsuccessful.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTMNEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-FEATURE IS TOP-LINE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "WRTMNEM.OUT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE "HEADING LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING TOP-LINE
           PERFORM SHOW-STATUS
           MOVE "DETAIL LINE" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING TOP-LINE
           PERFORM SHOW-STATUS
           CLOSE PRT-FILE
           STOP RUN.
       SHOW-STATUS.
           IF WS-STAT (1:1) = "0" DISPLAY "WRITTEN"
           ELSE DISPLAY "NOT WRITTEN" END-IF.
