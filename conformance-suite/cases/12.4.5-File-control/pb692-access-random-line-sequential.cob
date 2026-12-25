      *>--- conformance-case
      *> id: pb692-access-random-line-sequential
      *> rules: [SR-12.4.5.5.2-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb692-access-random-line-sequential-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.5.2 SR2: "The DYNAMIC and RANDOM phrases shall not
      *> be specified for a sequential file." A file of organization
      *> LINE SEQUENTIAL is one: the phrase stands in the ORGANIZATION
      *> clause of the format 3 entry alone, and "Format 3 shall be
      *> specified only for a sequential file or a report file"
      *> (§2023:12.4.5.2 SR11). The organization is new in 2023.
      *> Fails if only RECORD SEQUENTIAL organization is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB692N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb692n4.dat"
               ORGANIZATION IS LINE SEQUENTIAL
<<             ACCESS MODE IS RANDOM.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           CLOSE F.
           STOP RUN.
