      *>--- conformance-case
      *> id: merge-using-sort-file-second
      *> rules: [2014-SR-14.9.23.2-9, 2002-SR-14.8.23.2-9,
      *>    SR-14.9.24.3-9, 1985-SR-XI.4.1.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-14_9_23_2-9-control
      *>---
      *> §2014:14.9.23.2 SR9, §2023:14.9.24.3 SR9: "File-name-2,
      *> file-name-3, and file-name-4 shall be described in a file
      *> description entry that is not for a report file and is not a
      *> sort-merge file description entry." S2, the file-name-3, has a
      *> sort-merge file description entry; U2, the file-name-2,
      *> complies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSDU3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.dat".
           SELECT S2 ASSIGN TO "S2.dat".
           SELECT U2 ASSIGN TO "U2.dat".
           SELECT G1 ASSIGN TO "G1.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-REC.
          05 SW-K PIC 99.
          05 SW-X PIC X(2).
       SD S2.
       01 S2-REC.
          05 S2-K PIC XX.
          05 S2-X PIC X(2).
       FD U2.
       01 U2-REC PIC X(4).
       FD G1.
       01 G1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
<<         MERGE SW ASCENDING KEY SW-K USING U2 S2 GIVING G1.
           STOP RUN.
