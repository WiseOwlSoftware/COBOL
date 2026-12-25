      *>--- conformance-case
      *> id: pb260-accept-screen-at-phrase
      *> rules: []
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.1.3 SR5 — "Identifier-3 and identifier-4 shall be
      *> unsigned integer data items." Those two operands are the AT
      *> LINE NUMBER / COLUMN NUMBER positions of the ACCEPT statement's
      *> Format 3 (§2023:14.9.1.2; the measured figure notes record that AT
      *> and NUMBER are optional words, that the LINE/COLUMN brace
      *> carries choice indicators, and that the whole AT phrase sits
      *> inside one outer bracket). This is the ONLY source shape that
      *> can carry them: an ACCEPT with the AT phrase OMITTED writes
      *> neither operand, so it measures nothing about SR5.
      *> WS-L is PIC S9(3), a signed item, so this source is the shape
      *> SR5 forbids, and the compiler reports it with COBOL9812, which
      *> names the LINE phrase and quotes the rule. Fails if the AT
      *> phrase draws a syntax error, or if the statement is read as a
      *> device ACCEPT that drops the position operands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SCRW04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "ABCD".
       01 WS-L PIC S9(3) VALUE 1.
       01 WS-C PIC 9(3) VALUE 1.
       SCREEN SECTION.
       01 SG.
          05 SI-1 LINE 1 COL 1 PIC X(4) TO WS-A.
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT SG AT LINE NUMBER WS-L COLUMN NUMBER WS-C
             END-ACCEPT.
           STOP RUN.
