      *>--- conformance-case
      *> id: r85-use-output-while-a-report-file-is-opened
      *> rules: [1985-GR-XIII.4.8.4-5]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.8.4 GR5 b: with OUTPUT the procedure is executed
      *> "for any file open in the output mode or in the process of being
      *> opened in the output mode".
      *> RPT-B was closed WITH LOCK, so the OPEN OUTPUT is unsuccessful
      *> (38) while the file is in the process of being opened in the
      *> output mode: USE-OUTPUT is displayed. Each procedure ends the
      *> run unit, so what follows the unsuccessful statement is not
      *> asked for (§1985:VII.1.3.5 leaves it to the implementor).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7EUOO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-A ASSIGN TO "R7EUOOA"
               FILE STATUS IS FS-A.
           SELECT RPT-B ASSIGN TO "R7EUOOB"
               FILE STATUS IS FS-B.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-A REPORT IS REP-A.
       FD  RPT-B REPORT IS REP-B.
       WORKING-STORAGE SECTION.
       01  FS-A PIC XX VALUE "??".
       01  FS-B PIC XX VALUE "??".
       REPORT SECTION.
       RD  REP-A.
       01  DE-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       RD  REP-B.
       01  DE-B TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FILE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RPT-A.
       D-FILE-1.
           DISPLAY "USE-FILE " FS-A.
           STOP RUN.
       D-OUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       D-OUT-1.
           DISPLAY "USE-OUTPUT " FS-B.
           STOP RUN.
       D-EXT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       D-EXT-1.
           DISPLAY "USE-EXTEND " FS-B.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       P1.
           OPEN OUTPUT RPT-B.
           CLOSE RPT-B WITH LOCK.
           OPEN OUTPUT RPT-B.
           DISPLAY "NOT REACHED".
           STOP RUN.
