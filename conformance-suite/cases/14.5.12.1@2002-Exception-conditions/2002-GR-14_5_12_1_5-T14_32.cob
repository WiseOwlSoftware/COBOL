      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_32
      *> rules: [2002-GR-14.5.12.1.5-T14.32, 2014-GR-14.6.12.1.5-T14.42]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14: EC-I-O-LOGIC-ERROR | Fatal | I-O
      *> status "4x". A READ of a file that is not open gives I-O
      *> status 47, so with checking enabled the condition raised is
      *> EC-I-O-LOGIC-ERROR and the file's USE procedure sees that
      *> name. It ends the run unit itself, because what follows a
      *> critical status is the implementor's. A compiler that ties a
      *> 4x status to another exception-name, or raises none, prints
      *> another line.
      *> §2014:14.6.12.1.5 Table 14 has the same row, and
      *> §2014:9.1.12.6 GR7 the same status.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOLOGIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "NOFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INFILE.
       IO-ERR-P.
           DISPLAY "STATUS CLASS " FS (1:1)
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           READ INFILE
           DISPLAY "AFTER"
           STOP RUN.
