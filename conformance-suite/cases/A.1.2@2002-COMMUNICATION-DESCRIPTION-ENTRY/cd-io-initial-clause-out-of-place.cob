      *>--- conformance-case
      *> id: cd-io-initial-clause-out-of-place
      *> rules: [2002-SR-A.1.2.2-3, 1985-SR-XIV.2.2.3-3]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-io-initial-clause-out-of-place-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR3, under FORMATS 1 AND 3: "Except for the
      *> INITIAL clause, the optional clauses may be written in any
      *> order." So INITIAL has the one place the general format gives
      *> it, between FOR and I-O (§2002:A.1.2.1 format 3). The marked
      *> line has it after I-O, among the clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINITQ.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD CIO FOR I-O INITIAL
           STATUS KEY IS K.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
