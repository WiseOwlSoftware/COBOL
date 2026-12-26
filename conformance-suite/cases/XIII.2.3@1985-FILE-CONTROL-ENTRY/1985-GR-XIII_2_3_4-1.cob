      *>--- conformance-case
      *> id: 1985-GR-XIII_2_3_4-1
      *> rules: [1985-GR-XIII.2.3.4-1, 1985-GR-VII.2.7.4-6]
      *> accept: [85]
      *> requires: [A.4.11, padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.4 GR1: the file control entries of an external
      *> report file have "The same specification for the OPTIONAL
      *> phrase", "The same value of integer-1 in the RESERVE clause"
      *> and "The same specification for the PADDING CHARACTER clause".
      *> Both programs write all three alike, with the same
      *> organization and access mode, so XR is one file: the program
      *> OUTERP opens it and INNERP writes its report to it. Fails if a
      *> phrase is refused at an external report file, or if two equal
      *> entries give two file connectors: the file of INNERP is then
      *> not open.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL XR ASSIGN TO "XRDATA"
               PADDING CHARACTER IS "*"
               RESERVE 2 AREAS
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XR IS EXTERNAL
           REPORT IS RPT-O.
       REPORT SECTION.
       RD  RPT-O.
       01  DL-O TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XR.
           CALL "INNERP".
           CLOSE XR.
           DISPLAY "OUTER CLOSED".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL XR ASSIGN TO "XRDATA"
               PADDING CHARACTER IS "*"
               RESERVE 2 AREAS
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XR IS EXTERNAL
           REPORT IS RPT-I.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT-I.
       01  DL-I TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
       INNER-PARA.
           INITIATE RPT-I.
           GENERATE DL-I.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "INNER LINE " WS-LC-E.
           TERMINATE RPT-I.
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
