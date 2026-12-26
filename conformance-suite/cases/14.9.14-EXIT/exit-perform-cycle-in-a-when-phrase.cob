      *>--- conformance-case
      *> id: exit-perform-cycle-in-a-when-phrase
      *> rules: [SR-14.9.14.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: exit-perform-cycle-in-a-when-phrase-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR8: "The CYCLE phrase shall not be specified
      *> within an exception-checking PERFORM statement." The marked
      *> statement stands in a WHEN phrase of one, and no inline PERFORM
      *> statement is inside or around it.
      *> Fails if only the statements before the first WHEN phrase are
      *> examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPCYW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-I-O
<<             EXIT PERFORM CYCLE
           END-PERFORM.
           IF N = 1 DISPLAY "ONE".
           STOP RUN.
