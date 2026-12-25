      *>--- conformance-case
      *> id: exit-perform-cycle-in-f3-within-inline
      *> rules: [SR-14.9.14.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: exit-perform-cycle-in-f3-within-inline-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR8: "The CYCLE phrase shall not be specified
      *> within an exception-checking PERFORM statement." The
      *> exception-checking PERFORM statement stands in an inline
      *> PERFORM statement, where CYCLE would be allowed. Fails if the
      *> marked line is accepted in silence, as by a compiler that
      *> finds the inline PERFORM statement and asks no more.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPCYIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM 2 TIMES
               PERFORM
                   ADD 1 TO N
<<                 EXIT PERFORM CYCLE
               WHEN EC-I-O
                   DISPLAY "A"
               END-PERFORM
               ADD 3 TO N
           END-PERFORM.
           IF N = 8 DISPLAY "EIGHT" ELSE DISPLAY "NOT EIGHT".
           STOP RUN.
