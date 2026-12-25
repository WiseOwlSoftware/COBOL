      *>--- conformance-case
      *> id: suite02-advancing-operand-sd-item-flagged
      *> rules: [2002-SR-13.3.5.2-4, 2014-SR-13.4.5.2-4,
      *>    SR-13.4.6.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite02-advancing-operand-sd-item-control
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2002:13.3.5.2 SR4 (§2014:13.4.5.2, §2023:13.4.6.3): "A record description entry associated
      *> with file-name-1 shall not be specified in an input-output
      *> statement other than following the word FROM or the word
      *> INTO."
      *> The line whose sequence number area reads << is the one
      *> violation, the WRITE statement whose ADVANCING operand
      *> SW-N is an item of the record of the sort file; it is legal at
      *> 85, where the same program is the 85 test of that rule. Its
      *> control suite02-advancing-operand-sd-item-control is the
      *> program with the ADVANCING operand a working-storage item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3ADV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "TW3ADV.TMP".
           SELECT OF1 ASSIGN TO "TW3ADV.TXT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SW-REC.
           05  SW-N PIC 9.
           05  SW-K PIC X(3).
       FD  OF1.
       01  OF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
<<         WRITE OF-REC AFTER ADVANCING SW-N LINES.
