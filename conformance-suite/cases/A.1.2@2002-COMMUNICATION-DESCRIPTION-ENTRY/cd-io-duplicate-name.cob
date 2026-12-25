      *>--- conformance-case
      *> id: cd-io-duplicate-name
      *> rules: [2002-SR-A.1.2.2-15, 1985-SR-XIV.2.2.3-15]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-entry-refusal-control-io-names
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR15: "The data-names of the clauses shall be
      *> unique within the CD entry." The marked line breaks it:
      *> IO-TERM is named twice in the input-output CD entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4A15.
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
<<         TEXT LENGTH IS IO-TERM.
       01 IO-1 PIC X(33) VALUE SPACE.
       01 IO-2 PIC X(33).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "0" TO
               EK (1).
           MOVE "T1" TO
               SD1 (1).
           DISPLAY "OK".
           STOP RUN.
