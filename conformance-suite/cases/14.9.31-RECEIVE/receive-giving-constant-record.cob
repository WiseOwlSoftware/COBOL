      *>--- conformance-case
      *> id: receive-giving-constant-record
      *> rules: [SR-14.9.31.3-2]
      *> requires: [A.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: receive-giving-constant-record-control
      *>---
      *> The leg of §2023:14.9.31.3 SR2: the CONSTANT RECORD clause.
      *> §2023:13.18.15.3 SR2 forbids the program too: "Neither the
      *> data item described by the subject of the entry nor any data
      *> item subordinate to the subject of the entry shall be
      *> specified as a receiving data item." So no program shows this
      *> part of the rule alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVCON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       01 L PIC 9(4) VALUE 0.
       01 K CONSTANT RECORD.
          05 KA PIC X(4) VALUE "ABCD".
       01 B.
          05 BA PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF L = 1
<<             RECEIVE FROM M GIVING K L
               END-RECEIVE
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
