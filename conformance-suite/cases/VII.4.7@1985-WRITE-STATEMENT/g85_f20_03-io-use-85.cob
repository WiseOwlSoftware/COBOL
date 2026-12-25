      *>--- conformance-case
      *> id: g85_f20_03-io-use-85
      *> rules: [1985-GR-VII.4.7.4-1, 1985-GR-VII.1.3.1-p2,
      *>     1985-GR-VII.4.3.4-4, 1985-GR-VII.1.3.5-p3,
      *>     1985-GR-VII.1.3.5-L2.4, 2014-GR-14.9.26.3-2]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-32, A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.7.4 GR1: "must be open in the output or extend
      *> mode at the time of the execution of this statement"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> A WRITE needs the file open in the output or extend mode: it
      *> succeeds in both (00) and a WRITE to a file open in the I-O
      *> mode ends 48.
      *> Sibling of the withdrawn g85_f20_03 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2003I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2003ui.dat"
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
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           DISPLAY "OUTPUT-WRITE=" ST
           CLOSE F
           OPEN EXTEND F
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           DISPLAY "EXTEND-WRITE=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST
           CLOSE F
           OPEN I-O F
           MOVE "DDDD" TO F-REC
           WRITE F-REC
           DISPLAY "UNREACHED"
           STOP RUN.
