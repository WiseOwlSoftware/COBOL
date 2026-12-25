      *>--- conformance-case
      *> id: cd-io-second-record-long
      *> rules: [2002-SR-A.1.2.2-14, 1985-SR-XIV.2.2.3-14]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-entry-refusal-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR14: "Record description entries following an
      *> input-output CD entry ... shall describe a record of exactly
      *> 33 alphanumeric character positions. Multiple redefinitions of
      *> this record are permitted; however, only the first
      *> redefinition may contain VALUE clauses." The marked line
      *> breaks it: the first record has 33 positions and the second
      *> 34. Fails if only the first record is measured.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4A14M.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           TEXT LENGTH IS IN-LEN.
       01 IN-1 PIC X(87) VALUE SPACE.
       01 IN-2 PIC X(87).
       CD COUT FOR OUTPUT
           DESTINATION COUNT IS D-CNT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1
           TEXT LENGTH IS O-LEN.
       01 OUT-1 PIC X(40) VALUE SPACE.
       01 OUT-2 PIC X(40).
       CD CIO FOR I-O
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN.
       01 IO-1 PIC X(33) VALUE SPACE.
<<     01 IO-2 PIC X(34).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "0" TO
               EK (1).
           MOVE "T1" TO
               SD1 (1).
           DISPLAY "OK".
           STOP RUN.
