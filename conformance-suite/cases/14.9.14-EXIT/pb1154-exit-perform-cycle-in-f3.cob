      *>--- conformance-case
      *> id: pb1154-exit-perform-cycle-in-f3
      *> rules: [SR-14.9.14.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb1154-exit-perform-cycle-in-f3-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR8: "The CYCLE phrase shall not be specified
      *> within an exception-checking PERFORM statement." The control
      *> writes EXIT PERFORM without CYCLE, which the first sentence of
      *> the same rule permits there. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
<<             EXIT PERFORM CYCLE
           WHEN EC-I-O
               DISPLAY "A"
           END-PERFORM.
           IF N = 1 DISPLAY "ONE".
           STOP RUN.
