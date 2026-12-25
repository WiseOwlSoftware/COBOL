      *>--- conformance-case
      *> id: receive-as-an-imperative-statement-85
      *> rules: [1985-SR-IV.6.4.2.3.1-p2, 1985-GR-IV.6.4.2.1.1-6]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [communication-facility-removed-2014]
      *>---
      *> §1985:IV.6.4.2.3.1 p2: RECEIVE is an imperative verb "Without
      *> the optional NO DATA and WITH DATA phrases", so it may stand
      *> where a format writes imperative-statement: here in the ON
      *> SIZE ERROR phrase of an ADD statement, with an imperative
      *> statement after it.
      *> The sum 1 fits in N, so the phrase is not executed and no
      *> message is received: the program shows N IS 1 alone. A
      *> compiler that takes RECEIVE for a conditional statement
      *> refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVIMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(20).
       01  N   PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-AREA PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO N
               ON SIZE ERROR
                   RECEIVE CD-IN MESSAGE INTO MSG
                   DISPLAY "SIZE ERROR"
           END-ADD.
           IF N = 1 DISPLAY "N IS 1".
           STOP RUN.
