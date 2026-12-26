      *>--- conformance-case
      *> id: cd-output-table-name-not-unique
      *> rules: [2002-SR-A.1.2.2-10, 1985-SR-XIV.2.2.3-10]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-entry-refusal-control-output-names
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.3 SR10: "Data-name-1, data-name-2, data-name-3,
      *> data-name-4, and data-name-5 must be unique within a CD
      *> entry." (§2002:A.1.2.2 SR10 has the same rule.) D-CNT is the
      *> name of the DESTINATION COUNT clause and of the SYMBOLIC
      *> DESTINATION clause, whose item stands in the destination
      *> table. Fails if only the names of the items outside the table
      *> are compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203CDT.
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
<<         SYMBOLIC DESTINATION IS D-CNT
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
           DISPLAY "OK".
           STOP RUN.
