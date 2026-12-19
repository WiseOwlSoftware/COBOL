      *>--- conformance-case
      *> id: 2002-GR-12_3_4_8_3-4
      *> rules: [2002-GR-12.3.4.8.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.8.3 GR4 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR4: "If the AUTOMATIC phrase is specified, the
      *> lock mode is automatic. Records are locked when any READ
      *> statement is executed."; what the text leaves to the
      *> implementor, which this test does not show: B.3 item 28: LOCK
      *> MODE clause and record locking "are dependent on the capability
      *> of the processor"; GR2: "If the processor does not support
      *> record locking, record locks have no effect". So B's READ may
      *> give 51 or 00 (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AFILE ASSIGN TO "LOCKW.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS FS-A.
       DATA DIVISION.
       FILE SECTION.
       FD  AFILE.
       01  AREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS-A PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT AFILE
           MOVE "AAAAA" TO AREC
           WRITE AREC
           CLOSE AFILE
           OPEN INPUT AFILE
           READ AFILE
           DISPLAY "A " FS-A
           DISPLAY AREC
           CLOSE AFILE
           STOP RUN.
