      *>--- conformance-case
      *> id: send-from-function-pointer-item
      *> rules: [SR-14.9.38.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: send-from-function-pointer-item-control
      *> source-format: fixed
      *> requires: [A.3-4]
      *>---
      *> §2023:14.9.38.3 SR3. Identifier-1 of the marked SEND statement
      *> is described with USAGE FUNCTION-POINTER.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SNDFPF IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC X(4).
       01  Z PIC X(4).
       PROCEDURE DIVISION USING A RETURNING Z.
       END FUNCTION SNDFPF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDFPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SNDFPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  FP USAGE FUNCTION-POINTER TO SNDFPF.
       01  REC USAGE FUNCTION-POINTER TO SNDFPF.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND TO "SRV1" FROM REC RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM SNDFPT.
