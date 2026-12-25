      *>--- conformance-case
      *> id: merge-giving-report-file-second
      *> rules: [SR-14.9.24.3-9, 2014-SR-14.9.23.2-9,
      *>    2002-SR-14.8.23.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge-giving-report-file-second-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR9: "File-name-2, file-name-3, and file-name-4
      *> shall be described in a file description entry that is not for
      *> a report file and is not a sort-merge file description entry."
      *> The rule is SR9 of §2014:14.9.23.2 and §2002:14.8.23.2 too. The
      *> first file of the GIVING phrase, F3, complies. The second, F4,
      *> is a report file.
      *> Fails if the checks look at the first file of the GIVING phrase
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGRF2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGRF2s.tmp".
           SELECT F1 ASSIGN TO "MRGRF21.dat".
           SELECT F2 ASSIGN TO "MRGRF22.dat".
           SELECT F3 ASSIGN TO "MRGRF23.dat".
           SELECT F5 ASSIGN TO "MRGRF25.dat".
           SELECT F4 ASSIGN TO "MRGRF24.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       FD  F5.
       01  R5 PIC X(4).
       FD  F4 REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3 F4.
           DISPLAY "DONE".
           STOP RUN.
