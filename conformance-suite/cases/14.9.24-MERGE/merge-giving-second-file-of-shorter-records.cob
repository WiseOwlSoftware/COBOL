      *>--- conformance-case
      *> id: merge-giving-second-file-of-shorter-records
      *> rules: [SR-14.9.24.3-12, 2014-SR-14.9.23.2-12,
      *>    2002-SR-14.8.23.2-12, 1985-SR-XI.4.1.3-11]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: merge-giving-second-file-of-shorter-records-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR12: "If the file description entry for
      *> file-name-4 describes fixed-length records, the file
      *> description entry for file-name-1 shall not describe a record
      *> that is larger than the record described for file-name-4."
      *> (§2014:14.9.23.2 SR12, §2002:14.8.23.2 SR12 and
      *> §1985:XI.4.1.3 SR11 are the same rule.)
      *> The records of the sort-merge file have 4 characters, those of
      *> G1, the first file of the GIVING phrase, 4, and those of G2,
      *> the second, 3. Fails if only the first file is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGGS2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGGS2S.TMP".
           SELECT F1 ASSIGN TO "MRGGS21.DAT".
           SELECT F2 ASSIGN TO "MRGGS22.DAT".
           SELECT G1 ASSIGN TO "MRGGS23.DAT".
           SELECT G2 ASSIGN TO "MRGGS24.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC 9(4).
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  G1.
       01  T1 PIC X(4).
       FD  G2.
       01  T2 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK
<<             USING F1 F2 GIVING G1 G2.
           DISPLAY "DONE".
           STOP RUN.
