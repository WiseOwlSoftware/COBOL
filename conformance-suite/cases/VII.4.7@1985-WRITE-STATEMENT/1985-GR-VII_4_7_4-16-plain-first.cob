      *>--- conformance-case
      *> id: 1985-GR-VII_4_7_4-16-plain-first
      *> rules: [1985-GR-VII.4.7.4-16]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.4 GR16: a WRITE without the ADVANCING phrase
      *> acts as AFTER ADVANCING 1 LINE, including the plain WRITEs
      *> that come BEFORE the first WRITE of the same file that names
      *> the phrase: "If the ADVANCING phrase is not used, automatic
      *> advancing will be provided by the implementor to act as if
      *> the user had specified AFTER ADVANCING 1 LINE." The counter
      *> of §1985:VII.3.7.4 GR9c.3 ("the LINAGE-COUNTER is incremented
      *> by the value one") shows it: after OPEN OUTPUT the device is
      *> at line 1, each of the two plain WRITEs moves it on by one
      *> (2, 3) and the AFTER ADVANCING 1 LINE WRITE that follows
      *> moves it on by one (4). A file that did not advance for the
      *> plain WRITEs before the first ADVANCING WRITE leaves the
      *> counter at 1 after them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5201A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PR-FILE ASSIGN TO "pb5201a-p.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PR-FILE LINAGE IS 20 LINES.
       01  PR-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
       P-PRINT.
           OPEN OUTPUT PR-FILE.
           MOVE "AAA" TO PR-REC.
           WRITE PR-REC.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "FIRST PLAIN WRITE  LC " WS-LC-E.
           MOVE "BBB" TO PR-REC.
           WRITE PR-REC.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "SECOND PLAIN WRITE LC " WS-LC-E.
           MOVE "CCC" TO PR-REC.
           WRITE PR-REC AFTER ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER ADVANCING 1  LC " WS-LC-E.
           CLOSE PR-FILE.
           STOP RUN.
