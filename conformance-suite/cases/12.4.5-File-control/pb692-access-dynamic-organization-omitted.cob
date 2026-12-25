      *>--- conformance-case
      *> id: pb692-access-dynamic-organization-omitted
      *> rules: [SR-12.4.5.5.2-2, 2014-SR-12.4.4.4.2-2,
      *>    2002-SR-12.3.4.4.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb692-access-dynamic-organization-omitted-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.5.2 SR2 (§2014:12.4.4.4.2, §2002:12.3.4.4.2): "The
      *> DYNAMIC and RANDOM phrases shall not be specified for a
      *> sequential file." The entry has no ORGANIZATION clause, so F is
      *> a sequential file by §2023:12.4.5.10.3 GR6: "When the
      *> ORGANIZATION clause is not specified, sequential organization
      *> with the RECORD SEQUENTIAL phrase is implied".
      *> Fails if only a written ORGANIZATION IS SEQUENTIAL is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB692N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb692n3.dat"
<<             ACCESS MODE IS DYNAMIC.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           CLOSE F.
           STOP RUN.
