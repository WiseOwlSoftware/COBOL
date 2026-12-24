      *>--- conformance-case
      *> id: 1985-GR-VII_4_5_4-1-use-85
      *> rules: [1985-GR-VII.4.5.4-1]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR1: "must be open in the I-O mode at the
      *> time of execution of this statement"
      *> §1985:VII.1.3.5: "The execution of a REWRITE statement is
      *> attempted on a file not open in the I-O mode"
      *> REWRITE needs the file open in the I-O mode: it succeeds
      *> there (00) and, after the READ of the same file in the input
      *> mode, ends 49.
      *> Sibling of the withdrawn 1985-GR-VII_4_5_4-1 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTESTU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO DISK1
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERR-P.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "AAAAA" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN I-O F.
           READ F
               AT END DISPLAY "EOF"
           END-READ.
           MOVE "BBBBB" TO F-REC.
           REWRITE F-REC.
           DISPLAY WS-STAT.
           CLOSE F.
           OPEN INPUT F.
           READ F
               AT END DISPLAY "EOF"
           END-READ.
           DISPLAY F-REC.
           REWRITE F-REC.
           STOP RUN.
