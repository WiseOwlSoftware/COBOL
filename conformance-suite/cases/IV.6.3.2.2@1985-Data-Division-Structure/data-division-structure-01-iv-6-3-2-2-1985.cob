      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IV_6_3_2_2_1
      *> rules: [1985-FMT-IV.6.3.2.2.1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.3.2.2.1 (Data Division Structure). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDSTRUCT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-A.
           05  FLD-A PIC X(3) VALUE "ONE".
       77  ITEM-B PIC X(3) VALUE "TWO".
       01  REC-C PIC X(5) VALUE "THREE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FLD-A.
           DISPLAY ITEM-B.
           DISPLAY REC-C.
           EXIT PROGRAM.
       END PROGRAM DDSTRUCT.
      *>--- test
      *> id: pb5071-fd-varying-without-record-85
      *> rules: [1985-FMT-IV.6.3.2.2.1]
      *>---
      *> §1985:IV.6.3.2.2.1 prints the file section as
      *> "file-description-entry {record-description-entry} ...", and
      *> §1985:IV.2.1.4: "When braces, { } , enclose a portion of a
      *> general format, one of the options contained within the
      *> braces must be either explicitly specified or implicitly
      *> selected." The FD below is followed by no record description
      *> entry; its RECORD IS VARYING clause does not stand in for one
      *> at 85. A refusal at 85: a compiler that accepts it fails
      *> (kb/Work PB5071).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5071FM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VAR-FILE ASSIGN TO "N5071FM".
       DATA DIVISION.
       FILE SECTION.
       FD  VAR-FILE
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5924-group-before-rd-85
      *> rules: [1985-FMT-IV.6.3.2.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:XIII.3.4 (cite.py: OK): "must begin with a report description entry (RD entry) and be followed by one or more report group description entries"
      *> A report group description entry ahead of every RD is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "nord85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       REPORT SECTION.
       01  DE-0 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "XXX".
       RD  R-1.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb5924-rd-without-group-85
      *> rules: [1985-FMT-IV.6.3.2.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:XIII.3.4 (cite.py: OK): "must begin with a report description entry (RD entry) and be followed by one or more report group description entries"
      *> An RD followed by no report group description entry is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "nogrp85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
