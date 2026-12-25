      *>--- conformance-case
      *> id: e85-report-file-use-of-own-program
      *> rules: [1985-GR-XIII.4.8.4-1, 1985-SR-XIII.4.8.3-6]
      *> accept: [85]
      *> requires: [A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.8.4 GR1: "Declarative procedures may be included
      *> in any COBOL source program irrespective of whether the
      *> program contains or is contained within another program", and
      *> "Only a declarative within the separately compiled program
      *> that contains the statement which caused the qualifying
      *> condition is invoked". Each of three programs opens EXTEND a
      *> report file that is not present, status 35: E85A20, E85A20I,
      *> which it contains, and the separately compiled E85A20S. The
      *> USE procedures of E85A20 and of E85A20S are both ON EXTEND, so
      *> each would qualify for the file of the other: each program
      *> shows its own procedure and no other. A compiler that keeps
      *> the declaratives of a mode for the run unit runs that of
      *> E85A20 in E85A20S. The procedures call the next program and
      *> the last one ends the run, so what the implementor does after
      *> a critical status decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A20.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "E85A20A.PRT"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS RP1.
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       REPORT SECTION.
       RD  RP1.
       01  DET1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       D1-P.
           DISPLAY "USE OF E85A20 " ST.
           CALL "E85A20I".
           DISPLAY "E85A20I RETURNED".
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN EXTEND P1.
           DISPLAY "P1 OPENED".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A20I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P2 ASSIGN TO "E85A20B.PRT"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  P2 REPORT IS RP2.
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       REPORT SECTION.
       RD  RP2.
       01  DET2 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON P2.
       D2-P.
           DISPLAY "USE OF E85A20I " ST.
           CALL "E85A20S".
           DISPLAY "E85A20S RETURNED".
           STOP RUN.
       END DECLARATIVES.
       SUB SECTION.
       S1.
           OPEN EXTEND P2.
           DISPLAY "P2 OPENED".
           STOP RUN.
       END PROGRAM E85A20I.
       END PROGRAM E85A20.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A20S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P3 ASSIGN TO "E85A20C.PRT"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  P3 REPORT IS RP3.
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       REPORT SECTION.
       RD  RP3.
       01  DET3 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       D3-P.
           DISPLAY "USE OF E85A20S " ST.
           STOP RUN.
       END DECLARATIVES.
       SUB SECTION.
       S1.
           OPEN EXTEND P3.
           DISPLAY "P3 OPENED".
           STOP RUN.
       END PROGRAM E85A20S.
