      *>--- conformance-case
      *> id: 2002-SR-14_8_1_2-2
      *> rules: [2002-SR-14.8.1.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.2 SR2 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR2: Mnemonic-name-1 shall be specified in the
      *> SPECIAL-NAMES paragraph ... and shall be associated with a
      *> hardware device; what the text leaves to the implementor, which
      *> this test does not show: A hardware device is named in
      *> SPECIAL-NAMES only by an implementor-name (8.3.1.1.2 p1). Which
      *> names exist (CONSOLE here) is the implementor's choice. GR2 and
      *> GR5 also leave the device and the transfer size to the
      *> implementor (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.1-5); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ACCMNEM.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-FLAG    PIC X VALUE "N".
000600 01  WS-IN      PIC X(10) VALUE "UNCHANGED".
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     IF WS-FLAG = "Y"
001000         ACCEPT WS-IN
001100         END-ACCEPT
001200     END-IF
001300     DISPLAY "ACCEPT FORMAT 1 COMPILED"
001400     DISPLAY WS-IN
001500     STOP RUN.
