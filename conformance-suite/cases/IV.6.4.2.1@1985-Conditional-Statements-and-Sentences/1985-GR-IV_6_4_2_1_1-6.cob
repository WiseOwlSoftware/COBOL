      *>--- conformance-case
      *> id: 1985-GR-IV_6_4_2_1_1-6
      *> rules: [1985-GR-IV.6.4.2.1.1-6, 1985-GR-IV.6.4.2.1.1.1-5,
      *>    1985-SR-IV.6.4.2.3.1-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows the statement and its place"}
      *> control: 1985-GR-IV_6_4_2_1_1-6-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.1.1 GR6: "A RECEIVE statement that specifies a
      *> NO DATA or WITH DATA phrase." is a conditional statement. In
      *> an in-line PERFORM only imperative-statement-1 may stand
      *> (§1985:VI.6.21.2). The marked statement has the NO DATA phrase
      *> and no END-RECEIVE, so it is not an imperative statement.
      *> Fails if the RECEIVE with the NO DATA phrase is taken for an
      *> imperative statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG PIC X(80).
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-IN-AREA PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           STOP RUN.
       RCV-PARA.
           PERFORM 1 TIMES
<<             RECEIVE CD-IN MESSAGE INTO WS-MSG NO DATA CONTINUE
           END-PERFORM.
