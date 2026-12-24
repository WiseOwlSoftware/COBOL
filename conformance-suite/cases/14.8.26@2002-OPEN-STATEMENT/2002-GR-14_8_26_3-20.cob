      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-20
      *> rules: [2002-GR-14.8.26.3-20, 2014-SR-8.10-T1.50]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.3 GR20 (OPEN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR6: if the ALL phrase is specified on the OPEN
      *> statement, the LOCK MODE clause shall be specified in the file
      *> control entry. The test uses SHARING WITH ALL OTHER with no
      *> LOCK MODE; what the text leaves to the implementor, which this
      *> test does not show: B.3: 'the SHARING phrase on the OPEN
      *> statement [is] dependent on the capabilities of the processor'.
      *> GR20 makes SHARING effective only for shareable files, so
      *> whether the phrase acts or is ignored is the processor's. Only
      *> acceptance is portable (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-24); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTEST2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SHRTST2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SHARING WITH NO OTHER SFILE
           DISPLAY "OPEN-OUT " FS
           MOVE "WORLD" TO SREC
           WRITE SREC
           CLOSE SFILE
           OPEN INPUT SHARING WITH READ ONLY SFILE
           DISPLAY "OPEN-IN " FS
           READ SFILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY "REC " SREC
           END-READ
           CLOSE SFILE
           STOP RUN.
