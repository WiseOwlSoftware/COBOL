      *>--- conformance-case
      *> id: cd-initial-clause-out-of-place
      *> rules: [2002-SR-A.1.2.2-3]
      *> flag: {kind: syntax, at: [2002]}
      *> control: cd-initial-clause-out-of-place-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR3: "Except for the INITIAL clause, the
      *> optional clauses may be written in any order." So INITIAL has
      *> the one place the general format gives it, between FOR and
      *> INPUT (§2002:A.1.2.1 format 1). The marked line has it after
      *> INPUT. Fails if the program is accepted with no diagnostic at
      *> the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINITF.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD CM-IN FOR INPUT INITIAL
           SYMBOLIC QUEUE IS SQ
           MESSAGE COUNT IS MC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
