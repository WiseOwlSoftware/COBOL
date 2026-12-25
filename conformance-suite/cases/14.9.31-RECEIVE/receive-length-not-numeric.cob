      *>--- conformance-case
      *> id: receive-length-not-numeric
      *> rules: [SR-14.9.31.3-3]
      *> requires: [A.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb4743-receive-length-not-integer-control
      *>---
      *> §2023:14.9.31.3 SR3: "Data-name-2 shall be an integer data item
      *> of the class numeric." WS-CHARS is alphanumeric. Its content
      *> is digits and it has no decimal positions, so only its class
      *> is wrong. The control writes the numeric WS-LEN there.
      *> Fails if the rule is taken to ask for no decimal positions
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVLENX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       01 WS-CHARS PIC X(4) VALUE "0008".
       PROCEDURE DIVISION.
       MAIN-P.
<<         RECEIVE MT GIVING WS-MSG WS-CHARS
           END-RECEIVE.
           STOP RUN.
