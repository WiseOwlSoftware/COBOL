      *>--- conformance-case
      *> id: SR-14_8_3_3-p1
      *> rules: [SR-14.8.3.3-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.3 (SR-14.8.3.3-p1): "If either of the operands
      *> is an object reference, the corresponding item shall be an
      *> object reference, and ..."
      *> An object reference returned into an alphanumeric item is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8).
       PROCEDURE DIVISION.
       M-P.
           CALL "RETSUB7" AS NESTED RETURNING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSUB7.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           GOBACK.
       END PROGRAM RETSUB7.
       END PROGRAM RETOBJ.
