      *>--- conformance-case
      *> id: cd-io-second-record-subordinate-value
      *> rules: [2002-SR-A.1.2.2-14, 1985-SR-XIV.2.2.3-14]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-second-record-group-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR14 (§1985:XIV.2.2.3 SR14): "Multiple
      *> redefinitions of this record are permitted; however, only the
      *> first redefinition may contain VALUE clauses." The second
      *> record of the input-output CD is a group of 33 positions,
      *> and the marked entry subordinate to it has a VALUE clause.
      *> Fails if the VALUE clause is looked for on the level 01 entry
      *> of a later record only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSRIO.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           TEXT LENGTH IS IN-LEN.
       01 IN-1 PIC X(87) VALUE SPACE.
       01 IN-2.
          02 IN-2A PIC X(80).
          02 IN-2B PIC X(7).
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
       01 IO-2.
          02 IO-2A PIC X(30).
<<        02 IO-2B PIC X(3) VALUE "X".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "0" TO
               EK (1).
           MOVE "T1" TO
               SD1 (1).
           DISPLAY "OK".
           STOP RUN.
