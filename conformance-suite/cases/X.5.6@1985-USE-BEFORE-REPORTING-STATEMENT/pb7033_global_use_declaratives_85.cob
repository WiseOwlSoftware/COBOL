      *>--- conformance-case
      *> id: pb7033_global_use_declaratives_85
      *> rules: [1985-FMT-X.5.6.2, 1985-GR-X.5.6.4-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.5.6.2 prints USE [GLOBAL] BEFORE REPORTING
      *> identifier-1:
      *> the declarative CF-SEC below writes GLOBAL. §1985:X.5.6.4 GR1
      *> gives the order of precedence for selecting a declarative when
      *> programs are contained in others: the declarative within the
      *> program that contains the statement which caused the qualifying
      *> condition; then "The declarative in which the GLOBAL phrase is
      *> specified and which is within the program directly containing
      *> the program which was last examined". PB7033-RB, contained in
      *> PB7033-RA, has no declarative, so RA's GLOBAL declaratives are
      *> selected for the two conditions RB causes: the TERMINATE that
      *> presents the control footing CF-FIN of the global report RPT-1,
      *> and the at end condition of a READ without AT END phrase on the
      *> global file GL-FILE, whose one record RA wrote. The second
      *> declarative omits the optional word ON of the §1985:X.5.5.2
      *> format.
      *> The legs fail if the declarative of the container does not run
      *> for a condition raised in the contained program, runs for
      *> neither condition, or runs at the wrong time: the lines "RA ERR
      *> DECLARATIVE" and "RA CF DECLARATIVE" must each appear once,
      *> between "RB START" and "RB DONE", and in this order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-RA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB7033U1".
           SELECT GL-FILE ASSIGN TO "PB7033U2".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-1.
       FD  GL-FILE IS GLOBAL.
       01  GL-REC PIC X(5).
       REPORT SECTION.
       RD  RPT-1 IS GLOBAL
           CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       01  CF-FIN TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SEC SECTION.
           USE GLOBAL BEFORE REPORTING CF-FIN.
       CF-PARA.
           DISPLAY "RA CF DECLARATIVE".
       ERR-SEC SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE GL-FILE.
       ERR-PARA.
           DISPLAY "RA ERR DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT GL-FILE.
           MOVE "ONE.." TO GL-REC.
           WRITE GL-REC.
           CLOSE GL-FILE.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT-1.
           GENERATE DET-LINE.
           CALL "PB7033-RB".
           CLOSE RPT-FILE.
           DISPLAY "RA DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-RB.
       PROCEDURE DIVISION.
       RB-PARA.
           DISPLAY "RB START".
           OPEN INPUT GL-FILE.
           READ GL-FILE.
           READ GL-FILE.
           TERMINATE RPT-1.
           DISPLAY "RB DONE".
           EXIT PROGRAM.
       END PROGRAM PB7033-RB.
       END PROGRAM PB7033-RA.
