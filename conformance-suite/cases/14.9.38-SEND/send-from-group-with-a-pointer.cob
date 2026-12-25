      *>--- conformance-case
      *> id: send-from-group-with-a-pointer
      *> rules: [SR-14.9.38.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: send-from-group-with-a-pointer-control
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.38.3 SR3: "The data description entries of
      *> identifier-1 or any data items subordinate to it shall not
      *> contain" the POINTER clause, among others. R2, a pointer, is
      *> subordinate to REC, the identifier-1 of the marked statement.
      *> REC is of a STRONG type, because §2023:13.18.60.3 SR14 allows
      *> a pointer below level 1 only there. Fails if only identifier-1
      *> itself is examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDGPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RT TYPEDEF STRONG.
           05  R1 PIC XX.
           05  R2 USAGE POINTER.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  REC TYPE RT.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND TO "SRV1" FROM REC RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
