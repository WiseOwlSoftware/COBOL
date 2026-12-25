      *>--- conformance-case
      *> id: perform-until-exit-with-test-after
      *> rules: [SR-14.9.28.3-8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-until-exit-with-test-after-control
      *>---
      *> The leg of §2023:14.9.28.3 SR8: the TEST AFTER phrase in the
      *> statement of UNTIL EXIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM WITH TEST AFTER UNTIL EXIT
           EXIT PERFORM END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
