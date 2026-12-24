      *>--- conformance-case
      *> id: 2002-FMT-13_16_17_1
      *> rules: [2002-FMT-13.16.17.1, 2014-FMT-13.18.18.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.17.1 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR1:
      *> DESTINATION causes implicit MOVEs during the input distribution
      *> phase of a VALIDATE statement. The test puts it in a CD entry
      *> (Annex A syntax), not a data description entry; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DEST-A PIC X(5) VALUE "AAAAA".
       01  DEST-B PIC X(5) VALUE "BBBBB".
       01  IN-REC.
           05  IN-CODE PIC X(5) DESTINATION IS DEST-A DEST-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "TERM1" TO IN-CODE
           DISPLAY DEST-A
           DISPLAY DEST-B
           VALIDATE IN-REC
           DISPLAY DEST-A
           DISPLAY DEST-B
           STOP RUN.
