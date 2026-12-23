      *>--- conformance-case
      *> id: SR-14_8_3_3-p1-reverse
      *> rules: [SR-14.8.3.3-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.3 (SR-14.8.3.3-p1): "If either of the operands
      *> is an object reference, the corresponding item shall be an
      *> object reference, and ..."
      *> An alphanumeric item returned into an object reference is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETOBJ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       M-P.
           CALL "RETSUB8" AS NESTED RETURNING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSUB8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           GOBACK.
       END PROGRAM RETSUB8.
       END PROGRAM RETOBJ2.
