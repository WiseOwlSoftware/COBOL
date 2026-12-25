      *>--- conformance-case
      *> id: perform-until-exit-with-test-before
      *> rules: [SR-14.9.28.3-8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-until-exit-with-test-before-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM WITH TEST BEFORE UNTIL EXIT
           EXIT PERFORM END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
