      *>--- conformance-case
      *> id: r85-use-file-name-not-extend-for-a-report-file
      *> rules: [1985-GR-XIII.4.8.4-5, 1985-GR-VIII.4.8.4-5, 1985-GR-IX.4.8.4-5,
      *>    1985-GR-VII.4.6.4-5]
      *> accept: [85]
      *> requires: [A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.8.4 GR5 c: the EXTEND procedure is executed for any
      *> file in the process of being opened in the extend mode, "except
      *> those files referenced by file-name-1 in another USE statement
      *> specifying the same condition".
      *> RPT-A is named in a USE statement and does not exist, so its
      *> OPEN EXTEND is unsuccessful (35): USE-FILE is displayed (a), and
      *> USE-EXTEND is not. Each procedure ends the run unit, so what
      *> follows the unsuccessful statement is not asked for
      *> (§1985:VII.1.3.5 leaves it to the implementor).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7EUFE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-A ASSIGN TO "R7EUFEA"
               FILE STATUS IS FS-A.
           SELECT RPT-B ASSIGN TO "R7EUFEB"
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
           OPEN EXTEND RPT-A.
           DISPLAY "NOT REACHED".
           STOP RUN.
