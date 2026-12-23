      *>--- conformance-case
      *> id: SR-14_8_2_3_2-p1
      *> rules: [SR-14.8.2.3.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.3.2 (SR-14.8.2.3.2-p1): "If either the formal
      *> parameter or the corresponding argument is an object
      *> reference, the corresponding argument or formal ..."
      *> An alphanumeric argument for an object reference formal is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8).
       PROCEDURE DIVISION.
       M-P.
           CALL "OBJSUB" AS NESTED USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING L.
       S-P.
           GOBACK.
       END PROGRAM OBJSUB.
       END PROGRAM OBJARG.
