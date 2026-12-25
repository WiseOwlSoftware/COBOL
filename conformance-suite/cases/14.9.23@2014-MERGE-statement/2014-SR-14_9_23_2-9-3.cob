      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-9-3
      *> rules: [2014-SR-14.9.23.2-9, 2002-SR-14.8.23.2-9,
      *>    SR-14.9.24.3-9]
      *> requires: [A.4.11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_23_2-9-3-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.23.2 SR9: "File-name-2, file-name-3, and
      *> file-name-4 shall be described in a file description entry
      *> that is not for a report file and is not a sort-merge file
      *> description entry." The rule is SR9 of §2002:14.8.23.2 and
      *> §2023:14.9.24.3 too. RPF, a file of the USING phrase, is a
      *> report file.
      *> Fails if only the files of the GIVING phrase are asked for a
      *> REPORT clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRPTU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.dat".
           SELECT RPF ASSIGN TO "RPF.dat".
           SELECT U2 ASSIGN TO "U2.dat".
           SELECT G1 ASSIGN TO "G1.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-REC.
          05 SW-K PIC 99.
          05 SW-X PIC X(2).
       FD RPF REPORT IS RPT.
       FD U2.
       01 U2-REC PIC X(4).
       FD G1.
       01 G1-REC PIC X(4).
       REPORT SECTION.
       RD RPT.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
<<         MERGE SW ASCENDING KEY SW-K USING RPF U2 GIVING G1.
           STOP RUN.
