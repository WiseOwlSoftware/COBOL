      *>--- conformance-case
      *> id: 2002-GR-11_8_5_3-1
      *> rules: [2002-GR-11.8.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.5.3 GR1 (ENTRY-CONVENTION clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: the clause specifies the convention for
      *> activating the runtime element; SR: ENTRY-CONVENTION IS
      *> entry-convention-name-1; what the text leaves to the
      *> implementor, which this test does not show: GR2: 'The meaning
      *> of the entry convention specified by entry-convention-name-1 is
      *> implementor-defined' and the default convention is too. No name
      *> such as COBOL is guaranteed, so neither the clause's form nor
      *> its effect is portable (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.1-44); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 5.
       01 WS-TXT PIC X(5) VALUE SPACES.
       01 WS-ED  PIC Z(2)9.
       PROCEDURE DIVISION.
           CALL "ECSUB" USING WS-NUM WS-TXT
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           DISPLAY WS-TXT
           STOP RUN.
       END PROGRAM ECMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LK-ED  PIC Z(2)9.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(3).
       01 LK-TXT PIC X(5).
       PROCEDURE DIVISION USING LK-NUM LK-TXT.
           MOVE LK-NUM TO LK-ED
           DISPLAY "IN SUB " LK-ED
           ADD 37 TO LK-NUM
           MOVE "DONE" TO LK-TXT
           GOBACK.
       END PROGRAM ECSUB.
