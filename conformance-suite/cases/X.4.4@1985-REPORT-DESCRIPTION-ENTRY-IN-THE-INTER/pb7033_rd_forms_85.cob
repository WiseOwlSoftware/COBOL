      *>--- conformance-case
      *> id: pb7033_rd_forms_85
      *> rules: [1985-FMT-X.4.4.2, 1985-SR-X.4.2.3-3, 1985-FMT-X.4.2.2,
      *>    1985-FMT-XIII.3.7.2, 1985-FMT-XIII.3.5.2, 1985-SR-XIII.3.6.3-2, 1985-FMT-XIII.3.8.2]
      *> accept: [85]
      *> requires: [A.3-27, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.4.4.2 prints the report description entry with the
      *> optional words IS, CONTROL IS and CONTROLS ARE, PAGE LIMIT IS
      *> and PAGE LIMITS ARE, LINE and LINES: each RD below writes
      *> some of them and leaves others out, with and without the
      *> FINAL and data-name forms of the CONTROL clause, CODE, and
      *> HEADING, FIRST DETAIL, LAST DETAIL and FOOTING. The file
      *> description of a report file (format 3 of §1985:X.4.2.2) names
      *> its reports with REPORT IS, REPORT and REPORTS ARE; two
      *> reports share one file. Each program run opens the file,
      *> initiates one report, generates a detail line, terminates the
      *> report and shows a line.
      *> The legs fail if an RD or FD form is refused or a report does
      *> not run to its end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-RW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RF1 ASSIGN TO "PB7033W1".
           SELECT RF2 ASSIGN TO "PB7033W2".
           SELECT RF4 ASSIGN TO "PB7033W4".
           SELECT RF5 ASSIGN TO "PB7033W5".
           SELECT RF6 ASSIGN TO "PB7033W6".
           SELECT RF7 ASSIGN TO "PB7033W7".
           SELECT RF8 ASSIGN TO "PB7033W8".
           SELECT RF9 ASSIGN TO "PB7033W9".
           SELECT RFA ASSIGN TO "PB7033WA".
           SELECT RFB ASSIGN TO "PB7033WB".
           SELECT RFC ASSIGN TO "PB7033WC".
           SELECT RFD ASSIGN TO "PB7033WD".
           SELECT RFE ASSIGN TO "PB7033WE".
           SELECT RFF ASSIGN TO "PB7033WF".
       DATA DIVISION.
       FILE SECTION.
       FD  RF1
           IS EXTERNAL IS GLOBAL
           BLOCK CONTAINS 2 TO 4 RECORDS
           RECORD CONTAINS 5 TO 80 CHARACTERS
           LABEL RECORDS ARE STANDARD
           VALUE OF SUITE-LABEL-ITEM IS "PB7033W1"
           CODE-SET IS ISO-SEQ
           REPORT IS RP1.
       FD  RF2
           REPORTS ARE RP2 RP3.
       FD  RF4
           GLOBAL
           BLOCK 4 CHARACTERS
           RECORD 80
           LABEL RECORD OMITTED
           REPORT RP4.
       FD  RF5
           EXTERNAL
           BLOCK 4 RECORDS
           RECORD IS VARYING IN SIZE TO 80 CHARACTERS
           LABEL RECORD IS STANDARD
           VALUE OF SUITE-LABEL-ITEM WSNB
           CODE-SET ISO-SEQ
           REPORT RP5.
       FD  RF6
           REPORT RP6.
       FD  RF7
           REPORT RP7.
       FD  RF8
           REPORT RP8.
       FD  RF9
           REPORT RP9.
       FD  RFA
           REPORT RPA.
       FD  RFB
           REPORT RPB.
       FD  RFC
           REPORT RPC.
       FD  RFD
           REPORT RPD.
       FD  RFE
           REPORT RPE.
       FD  RFF
           REPORT RPF.
       WORKING-STORAGE SECTION.
       01  WSNB PIC X(8) VALUE "PB7033W5".
       01  CTL1 PIC X VALUE "A".
       01  CTL2 PIC X VALUE "B".
       REPORT SECTION.
       RD  RP1
           CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01  DL1 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RP2
           CONTROLS ARE FINAL CTL1 CTL2
           PAGE LIMITS ARE 20 LINE.
       01  DL2 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RP3
           CONTROLS FINAL PAGE 30 LINES HEADING 1
           FIRST DETAIL 3 LAST DETAIL 25 FOOTING 28.
       01  DL3 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RP4
           CONTROL CTL1 PAGE LIMIT 10.
       01  DL4 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RP5
           PAGE LIMIT IS 10 LINE.
       01  DL5 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RP6
           CODE "R6" PAGE LIMITS 10.
       01  DL6 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RP7
           PAGE 10.
       01  DL7 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RP8.
       01  DL8 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RP9
           CONTROLS ARE CTL2.
       01  DL9 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPA
           CONTROL FINAL CTL1 PAGE LIMIT 10 LINES.
       01  DLA TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPB
           PAGE IS 10 LINES.
       01  DLB TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPC
           PAGE ARE 10 LINE.
       01  DLC TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPD
           IS GLOBAL PAGE LIMIT IS 10.
       01  DLD TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPE
           GLOBAL PAGE 10 LINES.
       01  DLE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPF
           CONTROLS CTL1 CTL2 PAGE LIMITS ARE 10.
       01  DLF TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RF1.
           INITIATE RP1.
           GENERATE DL1.
           TERMINATE RP1.
           DISPLAY "R1 ok".
           CLOSE RF1.
           OPEN OUTPUT RF2.
           INITIATE RP2.
           GENERATE DL2.
           TERMINATE RP2.
           DISPLAY "R2 ok".
           INITIATE RP3.
           GENERATE DL3.
           TERMINATE RP3.
           DISPLAY "R3 ok".
           CLOSE RF2.
           OPEN OUTPUT RF4.
           INITIATE RP4.
           GENERATE DL4.
           TERMINATE RP4.
           DISPLAY "R4 ok".
           CLOSE RF4.
           OPEN OUTPUT RF5.
           INITIATE RP5.
           GENERATE DL5.
           TERMINATE RP5.
           DISPLAY "R5 ok".
           CLOSE RF5.
           OPEN OUTPUT RF6.
           INITIATE RP6.
           GENERATE DL6.
           TERMINATE RP6.
           DISPLAY "R6 ok".
           CLOSE RF6.
           OPEN OUTPUT RF7.
           INITIATE RP7.
           GENERATE DL7.
           TERMINATE RP7.
           DISPLAY "R7 ok".
           CLOSE RF7.
           OPEN OUTPUT RF8.
           INITIATE RP8.
           GENERATE DL8.
           TERMINATE RP8.
           DISPLAY "R8 ok".
           CLOSE RF8.
           OPEN OUTPUT RF9.
           INITIATE RP9.
           GENERATE DL9.
           TERMINATE RP9.
           DISPLAY "R9 ok".
           CLOSE RF9.
           OPEN OUTPUT RFA.
           INITIATE RPA.
           GENERATE DLA.
           TERMINATE RPA.
           DISPLAY "RA ok".
           CLOSE RFA.
           OPEN OUTPUT RFB.
           INITIATE RPB.
           GENERATE DLB.
           TERMINATE RPB.
           DISPLAY "RB ok".
           CLOSE RFB.
           OPEN OUTPUT RFC.
           INITIATE RPC.
           GENERATE DLC.
           TERMINATE RPC.
           DISPLAY "RC ok".
           CLOSE RFC.
           OPEN OUTPUT RFD.
           INITIATE RPD.
           GENERATE DLD.
           TERMINATE RPD.
           DISPLAY "RD ok".
           CLOSE RFD.
           OPEN OUTPUT RFE.
           INITIATE RPE.
           GENERATE DLE.
           TERMINATE RPE.
           DISPLAY "RE ok".
           CLOSE RFE.
           OPEN OUTPUT RFF.
           INITIATE RPF.
           GENERATE DLF.
           TERMINATE RPF.
           DISPLAY "RF ok".
           CLOSE RFF.
           STOP RUN.
