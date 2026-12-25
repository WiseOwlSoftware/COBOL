      *>--- conformance-case
      *> id: redefines_below_level_1_in_communication
      *> rules: [2002-SR-13.16.42.2-4, 1985-SR-VI.5.10.3-4]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.42.2 SR4: "This clause shall not be specified in
      *> level 1 entries in the communication section."
      *> The control of g2-redefines-cd-level-01: the same program with
      *> the violation removed (the second record of the CD has no
      *> REDEFINES clause). CB2, an entry of level 05 there, has one.
      *> CREC-A and CREC-B describe one record area, so CB2 shows the
      *> characters stored in CA1.
      *> Fails if the clause is refused at every level.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C062.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           MESSAGE COUNT IS MC.
       01  CREC-A.
           05 CA1 PIC X(10).
           05 FILLER PIC X(77).
       01  CREC-B.
           05 CB1 PIC 9(10).
           05 CB2 REDEFINES CB1 PIC X(10).
           05 FILLER PIC X(77).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1234567890" TO CA1
           DISPLAY CB2
           DISPLAY "DONE"
           STOP RUN.
