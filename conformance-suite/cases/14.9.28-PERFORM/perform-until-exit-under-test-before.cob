      *>--- conformance-case
      *> id: perform-until-exit-under-test-before
      *> rules: [SR-14.9.28.3-8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-until-exit-under-test-before-control
      *>---
      *> §2023:14.9.28.3 SR8: "The UNTIL EXIT phrase shall not be
      *> specified in a PERFORM statement with or under a PERFORM
      *> statement with the VARYING phrase or either the TEST BEFORE or
      *> TEST AFTER phrase".
      *> The PERFORM statement with UNTIL EXIT is under one with the TEST
      *> BEFORE phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM WITH TEST BEFORE UNTIL N > 1
               ADD 1 TO N
<<             PERFORM UNTIL EXIT
                   EXIT PERFORM
               END-PERFORM
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
