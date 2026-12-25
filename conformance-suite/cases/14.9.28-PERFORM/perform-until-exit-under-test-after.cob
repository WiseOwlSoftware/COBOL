      *>--- conformance-case
      *> id: perform-until-exit-under-test-after
      *> rules: [SR-14.9.28.3-8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-until-exit-under-test-after-control
      *>---
      *> The leg of §2023:14.9.28.3 SR8: UNTIL EXIT under an inline
      *> PERFORM with the TEST AFTER phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM WITH TEST AFTER UNTIL N > 1
               ADD 1 TO N
<<             PERFORM UNTIL EXIT
                   EXIT PERFORM
               END-PERFORM
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
