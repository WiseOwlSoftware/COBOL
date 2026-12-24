      *>--- conformance-case
      *> id: 2002-SR-13_13_2-5
      *> rules: [2002-SR-13.13.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.13.2 SR5: "The TYPE clause may be specified only in a
      *> level 1 entry and shall be specified in every level 1 entry."
      *> The legal side: each of the three level 1 entries has a TYPE
      *> clause and no other entry has one. The declaratives show that
      *> each group is a group of its type. The tests
      *> 2002-SR-13_13_2-5-2 and 2002-SR-13_13_2-5-3 hold the two
      *> refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEL1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X      PIC X(5) VALUE "DATA1".
       01  WS-CNT    PIC 9(2) VALUE 0.
       01  WS-CNT-E  PIC Z9.
       REPORT SECTION.
       RD  R1.
       01  RH1 TYPE REPORT HEADING.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "HEAD1".
       01  DTL TYPE DETAIL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) SOURCE WS-X.
       01  RF1 TYPE REPORT FOOTING.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "FOOT1".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-RH SECTION.
           USE BEFORE REPORTING RH1.
       D-RH-P.
           DISPLAY "BEFORE RH1".
       D-DTL SECTION.
           USE BEFORE REPORTING DTL.
       D-DTL-P.
           DISPLAY "BEFORE DTL".
       D-RF SECTION.
           USE BEFORE REPORTING RF1.
       D-RF-P.
           DISPLAY "BEFORE RF1".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DTL
           ADD 1 TO WS-CNT
           MOVE "DATA2" TO WS-X
           GENERATE DTL
           ADD 1 TO WS-CNT
           TERMINATE R1
           CLOSE RPT-FILE
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "GENERATED " WS-CNT-E
           DISPLAY "DONE"
           STOP RUN.
