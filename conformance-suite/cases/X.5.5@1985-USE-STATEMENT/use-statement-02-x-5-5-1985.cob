      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-X_5_5_3-1-use-85
      *> rules: [1985-SR-X.5.5.3-1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.6.4 GR5: "for any file open in the extend mode
      *> or in the process of being opened in the extend mode"
      *> One USE statement names several files and a second names a
      *> mode: F1 and F2 each execute the first procedure (the READ
      *> of an empty file is the at end condition without an AT END
      *> phrase), and the OPEN EXTEND of the absent F3 executes the
      *> mode procedure.
      *> Sibling of the withdrawn 1985-SR-X_5_5_3-1 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEMULTU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1.
           SELECT F2 ASSIGN TO DISK2.
           SELECT F3 ASSIGN TO DISK3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       FD  F2 LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(10).
       FD  F3 LABEL RECORDS ARE STANDARD.
       01  R3 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F1 F2.
       ERR-PARA.
           DISPLAY "USE F1 F2".
       EXT-SEC SECTION.
           USE GLOBAL AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       EXT-PARA.
           DISPLAY "USE EXTEND".
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           OPEN INPUT F1 F2.
           READ F1.
           READ F2.
           CLOSE F1 F2.
           DISPLAY "CLOSED".
           OPEN EXTEND F3.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM USEMULTU.
