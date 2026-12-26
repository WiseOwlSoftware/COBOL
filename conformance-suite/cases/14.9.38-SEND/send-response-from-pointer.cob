      *>--- conformance-case
      *> id: send-response-from-pointer
      *> rules: [SR-14.9.38.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: send-to-not-message-tag-control
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.38.3 SR3: identifier-1 shall not contain
      *> "the POINTER clause". The marked statement has the format that
      *> answers a requestor; the rule stands under no heading of a
      *> format, and identifier-1 is an operand of both.
      *> Fails if identifier-1 is examined only in the format with the
      *> RETURNING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  REC USAGE POINTER.
       01  T PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND TO MT FROM REC
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
