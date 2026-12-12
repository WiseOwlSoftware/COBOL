      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-pd-header-missing-85
      *> rules: [1985-SR-IV.6.4.1.4.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.6.4.1.4.1 (cite.py: OK): "The Procedure Division is identified by, and must begin with, the following header"
      *> Procedures follow the Data Division with no PROCEDURE DIVISION header: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDNOHDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W  PIC 9 VALUE 1.
       P1.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: pb5924-proc-div-no-header-85
      *> rules: [1985-SR-IV.6.4.1.4.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.5.1 (cite.py: OK): "The Procedure Division is identified by, and must begin with, the following header"
      *> A Procedure Division with no PROCEDURE DIVISION header: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOHDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       P1.
           DISPLAY W-A.
           STOP RUN.
      *>--- test
      *> id: pb5924-proc-div-using-ok-85
      *> rules: [1985-SR-IV.6.4.1.4.1-p1, 1985-SR-X.5.1-p4]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:X.5.1 (cite.py: OK): "Data-name-1 must be defined as a level 01 entry or a level 77 entry in the Linkage Section"
      *> PROCEDURE DIVISION USING an 01 and a 77 Linkage item, the 01 the object of a REDEFINES elsewhere
      *> in the Linkage Section: legal; prints the parameters and the redefinition's second half.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBP" USING W-A W-B.
           EXIT PROGRAM.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Y PIC X(4) VALUE "SSSS".
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-R REDEFINES LK-A.
           05  LK-R1 PIC X(2).
           05  LK-R2 PIC X(2).
       77  LK-B PIC X(4).
       PROCEDURE DIVISION USING LK-A LK-B.
       P2.
           DISPLAY LK-A " " LK-R2 " " LK-B.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: 1985-SR-IV_6_4_1_4_2-p1
      *> rules: [1985-SR-IV.6.4.1.4.2-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.1.4.2 p1 (Procedure Division Structure). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.6.4.1.4.2-p1: the Procedure Division body in Format 1
      * with declaratives and section headers carrying segment-numbers.
      * Expect: S10 / S60 / FMT1 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDFMT1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S06FMT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC  PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION 10.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-A.
           DISPLAY "D-A".
       END DECLARATIVES.
       MAIN-S SECTION 10.
       M0.
           DISPLAY "S10".
           PERFORM IND-S.
           DISPLAY "FMT1 OK".
           EXIT PROGRAM.
       IND-S SECTION 60.
       I-A.
           DISPLAY "S60".
       END PROGRAM PDFMT1.
      *>--- test
      *> id: pb5924-pd-body-leading-sentence-85
      *> rules: [1985-SR-IV.6.4.1.4.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.6.4.1.4.2 (cite.py: OK): "The body of the Procedure Division must conform to one of the following formats"
      *> A sentence precedes the first paragraph-name: the body matches neither format 1 (sections)
      *> nor format 2 ({paragraph-name. [sentence]...}...): refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDLEAD.
       PROCEDURE DIVISION.
           DISPLAY "LEAD".
       P1.
           DISPLAY "P1".
           STOP RUN.
