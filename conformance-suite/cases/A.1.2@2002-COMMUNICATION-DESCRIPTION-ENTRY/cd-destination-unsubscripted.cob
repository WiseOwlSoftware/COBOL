      *>--- conformance-case
      *> id: cd-destination-unsubscripted
      *> rules: [2002-SR-A.1.2.2-12, 1985-SR-XIV.2.2.3-12]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-entry-refusal-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR12: "If the DESTINATION TABLE OCCURS clause is
      *> specified, data-name-4 and data-name-5 may be referenced only
      *> by subscripting." The marked line breaks it: data-name-5 is
      *> referenced without a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4A12D.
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
       01 IO-2 PIC X(33).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "0" TO
               EK (1).
           MOVE "T1" TO
<<             SD1.
           DISPLAY "OK".
           STOP RUN.
