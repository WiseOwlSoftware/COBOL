      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-9
      *> rules: [2002-GR-14.8.29.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR9 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR9: if the record operation conflict condition
      *> exists... a) The file position indicator is unchanged. b) A
      *> value is placed into the I-O status... e) The READ statement is
      *> unsuccessful; what the text leaves to the implementor, which
      *> this test does not show: B.3: 'The LOCK MODE clause... and all
      *> of the record locking phrases... are dependent on the
      *> capability of the processor'; 'The SHARING clause... dependent
      *> on the capabilities of the processor'. Whether a conflict ever
      *> arises is open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDCONF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "CONFL.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS STA.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(4).
       WORKING-STORAGE SECTION.
       01  STA PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FA
           MOVE "REC1" TO RA
           WRITE RA
           MOVE "REC2" TO RA
           WRITE RA
           CLOSE FA
           OPEN INPUT FA
           READ FA
           DISPLAY "FA STATUS " STA
           DISPLAY RA
           READ FA
           DISPLAY RA
           CLOSE FA
           STOP RUN.
