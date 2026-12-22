      *>--- conformance-case
      *> id: pb7920-default-function-move-invalid
      *> rules: [SR-13.18.17.3-2]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7920-default-function. ISO
      *> §2023:13.18.17.3 SR2 asks a valid MOVE statement from
      *> identifier-1 to the subject of the entry; the alphabetic
      *> item A receives no numeric function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920DR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC A(3) DEFAULT IS FUNCTION ABS(1).
       PROCEDURE DIVISION.
           VALIDATE G
           STOP RUN.
