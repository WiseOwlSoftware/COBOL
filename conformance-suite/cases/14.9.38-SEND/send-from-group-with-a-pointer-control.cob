      *>--- conformance-case
      *> id: send-from-group-with-a-pointer-control
      *> rules: [SR-14.9.38.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Control of send-from-group-with-a-pointer: no item of the
      *> strongly-typed group is a pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDGPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RT TYPEDEF STRONG.
           05  R1 PIC XX.
           05  R2 PIC X(8).
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  REC TYPE RT.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SEND TO "SRV1" FROM REC RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
