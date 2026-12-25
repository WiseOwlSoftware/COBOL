      *>--- conformance-case
      *> id: 1985-SR-XIV_2_2_3-7
      *> rules: [1985-SR-XIV.2.2.3-7, 2002-SR-A.1.2.2-7]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.3 SR7, §2002:A.1.2.2 SR7: "The optional clauses
      *> may be written in any order." All six clauses of an output CD
      *> are written in another order than the general format has: the
      *> DESTINATION TABLE OCCURS clause is third, after the SYMBOLIC
      *> DESTINATION clause it governs. Fails if a compiler needs the
      *> order of the format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDORDER.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           SYMBOLIC DESTINATION IS CD-DEST
           STATUS KEY IS CD-STAT
           DESTINATION TABLE OCCURS 2 TIMES
           TEXT LENGTH IS CD-LEN
           ERROR KEY IS CD-ERR
           DESTINATION COUNT IS CD-COUNT.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CD OK".
           STOP RUN.
