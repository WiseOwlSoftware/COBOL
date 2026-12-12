      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_1_3_5-p1-use-85
      *> rules: [1985-GR-VII.1.3.5-p1, 1985-GR-VII.1.3.5-p5]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "The I-O status is a two-character
      *> conceptual entity"
      *> §1985:VII.1.3.5 p5: "The following is a list of the values
      *> placed in the I-O status": each status shown (00, 10, 35) is
      *> the value that list gives the statement, and only one value
      *> applies to each.
      *> The I-O status is set by each OPEN, READ, WRITE and CLOSE
      *> before any USE procedure runs: 00, 10 and, for the absent
      *> file G, 35 shown inside its USE procedure.
      *> Sibling of the withdrawn 1985-GR-VII_1_3_5-p1 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P08IOSU.
      * 1985 VII.1.3.5 p1: the I-O status is set during the I-O
      * statement, before its AT END imperative statement and before
      * an applicable USE procedure, and the FILE STATUS item shows it.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P08F.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSF.
           SELECT G ASSIGN TO "P08NOFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSG.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  RECF PIC X(4).
       FD  G.
       01  RECG PIC X(4).
       WORKING-STORAGE SECTION.
       01  FSF PIC XX VALUE "XX".
       01  FSG PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       DECLARATIVES.
       GERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       GERR-1.
           DISPLAY "USE FSG=" FSG.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT F.
           DISPLAY "OPEN-OUT FSF=" FSF.
           MOVE "AAAA" TO RECF.
           WRITE RECF.
           DISPLAY "WRITE FSF=" FSF.
           CLOSE F.
           DISPLAY "CLOSE FSF=" FSF.
           OPEN INPUT F.
           READ F AT END DISPLAY "AT END 1 FSF=" FSF.
           DISPLAY "READ1 FSF=" FSF.
           READ F AT END DISPLAY "AT END 2 FSF=" FSF.
           CLOSE F.
           OPEN INPUT G.
           EXIT PROGRAM.
       END PROGRAM P08IOSU.
      *>--- test
      *> id: 1985-GR-VII_1_3_5-p3-use-85
      *> rules: [1985-GR-VII.1.3.5-p3]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "any that begin with the digit 3 or 4"
      *> §1985:VII.1.3.5: "because an OPEN statement with the INPUT,
      *> I-O, or EXTEND phrase is attempted on a non-optional file
      *> that is not present"
      *> A status beginning with 3 is critical: the OPEN INPUT of a
      *> non-optional file that is not present ends 35 and the USE
      *> procedure ends the run unit, leaving the implementor nothing
      *> to decide.
      *> Sibling of the withdrawn pb5924-seq-critical-after-use-85
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRITUSEU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "NOSUCH85P3U.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT " CLASS " WS-STAT (1:1).
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT SFILE.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM CRITUSEU.
      *>--- test
      *> id: pb5924-seq-critical-after-use-85
      *> rules: [1985-GR-VII.1.3.5-p3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VII.1.3.5 (cite.py: OK): "the implementor determines what action is taken after the execution of any applicable USE AFTER STANDARD EXCEPTION procedure"
      *> After the USE procedure for a critical status (35, 47), control returns
      *> to the statement after the failing one (DOC-A.1-218, GnuCOBOL).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRITUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "NOSUCH85P11.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT SFILE.
           DISPLAY "AFTER OPEN " WS-STAT.
           READ SFILE AT END DISPLAY "AT END" END-READ.
           DISPLAY "AFTER READ " WS-STAT.
           EXIT PROGRAM.
       END PROGRAM CRITUSE.
