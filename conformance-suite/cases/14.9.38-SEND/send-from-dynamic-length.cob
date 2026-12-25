      *>--- conformance-case
      *> id: send-from-dynamic-length
      *> rules: [SR-14.9.38.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: send-from-dynamic-length-control
      *> requires: [A.3-4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.38.3 SR3. A data item subordinate to identifier-1 of
      *> the marked SEND statement has the DYNAMIC LENGTH clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  REC.
           05  R1 PIC XX.
           05  R2 PIC X DYNAMIC LENGTH LIMIT 8.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND TO "SRV1" FROM REC RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
