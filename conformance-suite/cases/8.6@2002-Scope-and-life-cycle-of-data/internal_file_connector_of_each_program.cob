      *>--- conformance-case
      *> id: internal_file_connector_of_each_program
      *> rules: [2002-GR-8.6.2-p8, 2014-GR-8.6.2-p8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.6.2 and §2014:8.6.2: "If a data item or file
      *> connector is internal, the storage associated with it is
      *> associated only with the runtime module that describes it."
      *> Both programs describe a file F without the EXTERNAL clause.
      *> The connector of ICNSUB is another one: its OPEN succeeds
      *> while the F of ICNMAIN is open, and its CLOSE leaves that F
      *> open for the WRITE. One connector for both would give the
      *> statuses 41, 48 and 42.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ICNMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ICNMAIN.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT F
           DISPLAY "MAIN OPEN " FS
           CALL "ICNSUB"
           MOVE "MAIN" TO R
           WRITE R
           DISPLAY "MAIN WRITE " FS
           CLOSE F
           DISPLAY "MAIN CLOSE " FS
           STOP RUN.
       END PROGRAM ICNMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ICNSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ICNSUB.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT F
           DISPLAY "SUB OPEN " FS
           CLOSE F
           DISPLAY "SUB CLOSE " FS
           EXIT PROGRAM.
       END PROGRAM ICNSUB.
