      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-9-2
      *> rules: [2014-SR-14.9.23.2-9, 1985-SR-XI.4.1.3-5,
      *>    2002-SR-14.8.23.2-9, SR-14.9.24.3-9]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-14_9_23_2-9-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.3 SR5: "File-name-2, file-name-3, and file-name-4
      *> must be described in a file description entry, not in a
      *> sort-merge description entry, in the Data Division." (The later
      *> editions have the same rule: §2014:14.9.23.2 SR9,
      *> §2023:14.9.24.3 SR9.) File-name-4, the file of the GIVING
      *> phrase, has the sort-merge file description entry S2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSDG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.dat".
           SELECT U1 ASSIGN TO "U1.dat".
           SELECT U2 ASSIGN TO "U2.dat".
           SELECT S2 ASSIGN TO "S2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-REC.
          05 SW-K PIC XX.
          05 SW-X PIC X(2).
       FD U1.
       01 U1-REC PIC X(4).
       FD U2.
       01 U2-REC PIC X(4).
       SD S2.
       01 S2-REC.
          05 S2-K PIC XX.
          05 S2-X PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
<<         MERGE SW ASCENDING KEY SW-K USING U1 U2 GIVING S2.
           STOP RUN.
