      *>--- conformance-case
      *> id: pb336_optional_absent_read_46-use-85
      *> rules: [1985-GR-VII.1.3.5-2, 1985-GR-VII.4.4.4-3,
      *>    1985-GR-VII.4.4.4-4, 1985-GR-VII.4.4.4-10]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR13: "the OPEN statement sets the file
      *> position indicator to indicate that an optional input file
      *> is not present"
      *> §1985:VII.4.4.4 GR10: "or that an optional input file is not
      *> present"
      *> §1985:VII.4.4.4 GR12: "no valid next record has been
      *> established"
      *> An optional input file that is not present opens 05, its
      *> first READ is the at end condition (10), and the READ after
      *> it is 46, which takes no AT END phrase: the USE procedure of
      *> the file runs.
      *> Sibling of the withdrawn pb336_optional_absent_read_46_85
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB336U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL SQA ASSIGN TO "pb336ua.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SQA.
       01 SQA-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQA.
       D1P.
           IF FS = "46"
               DISPLAY "USE " FS
               STOP RUN
           END-IF.
       END DECLARATIVES.
       MAIN-PARA SECTION.
       MAIN-1.
           OPEN INPUT SQA
           DISPLAY "SEQ-ABSENT OPEN=" FS
           READ SQA AT END DISPLAY "AT END " FS END-READ
           READ SQA AT END DISPLAY "UNREACHED AT END" END-READ
           DISPLAY "UNREACHED"
           STOP RUN.
