      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-8
      *> rules: [2014-SR-14.9.36.2-8, 2002-SR-14.8.36.2-8,
      *>    SR-14.9.40.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_36_2-8-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.2 SR8 (§2002:14.8.36.2 SR8, §2023:14.9.40.3 SR8):
      *> "File-name-2 and file-name-3 shall be described in a file
      *> description entry that is not for a report file". RPF, the
      *> USING file, is a report file.
      *> Fails if a compiler asks for a report file in GIVING only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR8D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SR8DW.TMP".
           SELECT U ASSIGN TO "SR8DU.DAT".
           SELECT G ASSIGN TO "SR8DG.DAT".
           SELECT RPF ASSIGN TO "SR8DR.RPT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC 9(5).
       FD U.
       01 UR PIC X(5).
       FD G.
       01 GR PIC X(5).
       FD RPF REPORT IS RPT.
       REPORT SECTION.
       RD RPT PAGE LIMIT 60.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT U
           MOVE "00002" TO UR
           WRITE UR
           MOVE "00001" TO UR
           WRITE UR
           CLOSE U
           SORT SW ASCENDING KEY SR
<<             USING RPF
               GIVING G
           OPEN INPUT G
           READ G AT END DISPLAY "EMPTY" NOT AT END DISPLAY GR END-READ
           CLOSE G
           STOP RUN.
