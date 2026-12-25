      *>--- conformance-case
      *> id: send-from-program-pointer-item-control
      *> rules: [SR-14.9.38.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Control of send-from-program-pointer-item: identifier-1 and its
      *> subordinates have no the PROGRAM-POINTER clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDPPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  REC.
           05  R1 PIC XX.
           05  R2 PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SEND TO "SRV1" FROM REC RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
