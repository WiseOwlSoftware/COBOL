      *>--- conformance-case
      *> id: exit-perform-cycle-in-f3-within-inline-ok
      *> rules: [SR-14.9.14.3-8, GR-14.9.14.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of exit-perform-cycle-in-f3-within-inline: EXIT
      *> PERFORM without CYCLE, which §2023:14.9.14.3 SR8 permits
      *> there. By §2023:14.9.14.4 GR4 control passes to the end of
      *> the exception-checking PERFORM statement, so the inline
      *> PERFORM statement adds 3 each time: N is 2 times 4. Fails if
      *> EXIT PERFORM leaves the inline PERFORM statement, or is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPCYIN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM 2 TIMES
               PERFORM
                   ADD 1 TO N
                   EXIT PERFORM
               WHEN EC-I-O
                   DISPLAY "A"
               END-PERFORM
               ADD 3 TO N
           END-PERFORM.
           IF N = 8 DISPLAY "EIGHT" ELSE DISPLAY "NOT EIGHT".
           STOP RUN.
