      *>--- conformance-case
      *> id: perform-until-exit-with-test-after-control
      *> rules: [SR-14.9.28.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-until-exit-with-test-after:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM WITH TEST AFTER UNTIL N = 0
           EXIT PERFORM END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
