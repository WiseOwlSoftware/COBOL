      *>--- conformance-case
      *> id: 2002-GR-11_9_3-3-2
      *> rules: [2002-GR-11.9.3-3,
      *>    2002-GR-8.6.3-p5]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:11.9.3 GR3 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:11.9.3 GR3 draft, file-connector half: when an initial
      *> program is activated its file connectors are set to their initial
      *> state, "not to be in any open mode" (§2002:14.5.2.1.2.1 item 2).
      *> FILESUB opens its file and returns WITHOUT closing it. Because it
      *> is INITIAL, the second CALL finds the connector not open, so the
      *> second OPEN OUTPUT succeeds (status 00). Without INITIAL the file
      *> is still open and the second OPEN is refused with status 41.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "FILESUB"
           CALL "FILESUB"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILESUB IS INITIAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "w2s03-init.tmp"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           DISPLAY "OPEN STATUS " FS
           EXIT PROGRAM.
       END PROGRAM FILESUB.
       END PROGRAM MAINP.
