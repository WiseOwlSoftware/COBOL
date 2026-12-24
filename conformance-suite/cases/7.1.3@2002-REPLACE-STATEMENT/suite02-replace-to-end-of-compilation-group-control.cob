      *>--- conformance-case
      *> id: suite02-replace-to-end-of-compilation-group-control
      *> rules: [2002-GR-7.1.3.3-5, 2002-SR-13.14.2-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of suite02-replace-to-end-of-compilation-group-
      *> flagged: the program with REPLACE OFF after the first program,
      *> so the second program keeps its own TAG. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3RQA.
       REPLACE ==TAG== BY =="REPLACED"==.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       END PROGRAM TW3RQA.
       REPLACE OFF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3RQB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAG PIC X(6) VALUE "OWN-TG".
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM TW3RQB.
