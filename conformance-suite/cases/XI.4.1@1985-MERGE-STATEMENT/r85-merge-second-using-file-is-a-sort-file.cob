      *>--- conformance-case
      *> id: r85-merge-second-using-file-is-a-sort-file
      *> rules: [1985-SR-XI.4.1.3-5, 2002-SR-14.8.23.2-9,
      *>    2014-SR-14.9.23.2-9, SR-14.9.24.3-9]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-14_9_23_2-9-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.3 SR5: "File-name-2, file-name-3, and file-name-4
      *> must be described in a file description entry, not in a
      *> sort-merge description entry, in the Data Division."
      *> File-name-3, the second file of the USING phrase, has the
      *> sort-merge file description entry S2. (The later editions have
      *> the same rule: §2023:14.9.24.3 SR9.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7G04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "R7EMSD1".
           SELECT U1 ASSIGN TO "R7EMSD2".
           SELECT U2 ASSIGN TO "R7EMSD3".
           SELECT G1 ASSIGN TO "R7EMSD4".
           SELECT S2 ASSIGN TO "R7EMSD5".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SW-REC.
           05  SW-K PIC X(2).
           05  SW-X PIC X(2).
       FD  U1.
       01  U1-REC PIC X(4).
       FD  U2.
       01  U2-REC PIC X(4).
       FD  G1.
       01  G1-REC PIC X(4).
       SD  S2.
       01  S2-REC PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT U1 U2.
           CLOSE U1 U2.
<<         MERGE SW ASCENDING KEY SW-K USING U1 S2 GIVING G1.
           DISPLAY "DONE".
           STOP RUN.
