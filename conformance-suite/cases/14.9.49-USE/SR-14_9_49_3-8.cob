      *>--- conformance-case
      *> id: SR-14_9_49_3-8
      *> rules: [SR-14.9.49.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.49.3 SR8 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:9.1.13.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: Legal form (each file in one USE). But READ
      *> of an unopened file gives status 47, a fatal logic error after
      *> which continuing is the implementor's choice (9.1.13.1), so F2
      *> 47 and DONE are not portable. Use an at-end (nonfatal)
      *> condition on empty open files instead. (§2023:9.1.13.4 GR1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USETWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "F2DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       FD F2.
       01 F2-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX.
       01 FS2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       S1-P.
           DISPLAY "F1 " FS1.
       S2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       S2-P.
           DISPLAY "F2 " FS2.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           OPEN INPUT F1 F2.
           READ F1.
           READ F2.
           CLOSE F1 F2.
           DISPLAY "DONE".
           STOP RUN.
