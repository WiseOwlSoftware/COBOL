      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-11-2
      *> rules: [2002-SR-A.1.2.2-11]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-A_1_2_2-11-2-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR11: "If the DESTINATION TABLE OCCURS clause is
      *> not specified, one error key and one symbolic destination area
      *> are assumed. In this case, subscripting is not permitted when
      *> referencing these data items." The entry has no such clause
      *> and the marked statement subscripts the symbolic destination.
      *> Fails if the program is accepted with no diagnostic at the
      *> marked statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSUBF.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE "TERM1" TO SYM-DEST (1)
           DISPLAY "OK"
           STOP RUN.
