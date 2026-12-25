*>--- conformance-case
*> id: exit_perform_cycle
*> rules: [FMT-14.9.14.2, GR-14.9.14.4-5, SR-8.3.2.5-p1, SR-8.10-T1.21,
*>    2014-GR-14.9.13.3-10, 2014-SR-8.3.1.1.4-p1, 2002-SR-8.3.1.1.4-p1,
*>    2002-GR-14.8.13.3-10, 2002-SR-8.10-T1.11, 2014-SR-8.10-T1.14]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> CA32 (CONFORMANCE-FIX-QUEUE): EXIT PERFORM CYCLE inside an inline PERFORM VARYING passes control to
      *> the implicit CONTINUE preceding END-PERFORM (ISO 14.9.14.4 GR5b), so the VARYING augment + re-test
      *> STILL run. The VARYING augment is emitted as a trailing loop-body statement, so a bare C# continue
      *> would skip it — the buggy pre-fix behavior was an infinite loop (I stuck at 2 forever).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA32.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01  I-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               IF I = 2
                   EXIT PERFORM CYCLE
               END-IF
               MOVE I TO I-E
               DISPLAY I-E
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
