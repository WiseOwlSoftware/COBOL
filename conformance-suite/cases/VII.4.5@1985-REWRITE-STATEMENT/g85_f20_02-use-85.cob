      *>--- conformance-case
      *> id: g85_f20_02-use-85
      *> rules: [1985-GR-VII.4.5.4-1, 1985-GR-VII.2.5.4-1,
      *>    2014-GR-14.9.26.3-2]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR1: "must be open in the I-O mode at the
      *> time of execution of this statement"
      *> §1985:VII.1.3.5: "The execution of a REWRITE statement is
      *> attempted on a file not open in the I-O mode"
      *> REWRITE in the I-O mode replaces the record just read (00)
      *> and the new record is read back; a REWRITE of a file open in
      *> the input mode ends 49.
      *> Sibling of the withdrawn g85_f20_02 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2002U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2002u.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "REC1" TO F-REC
           WRITE F-REC
           MOVE "REC2" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           MOVE "NEW1" TO F-REC
           REWRITE F-REC
           DISPLAY "IO-REWRITE=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "IN-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           READ F AT END DISPLAY "IN-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           MOVE "BAD2" TO F-REC
           REWRITE F-REC
           DISPLAY "UNREACHED"
           STOP RUN.
