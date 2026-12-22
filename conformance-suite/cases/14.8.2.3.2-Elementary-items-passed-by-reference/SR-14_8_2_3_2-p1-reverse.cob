      *>--- conformance-case
      *> id: SR-14_8_2_3_2-p1-reverse
      *> rules: [SR-14.8.2.3.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.3.2 (SR-14.8.2.3.2-p1): "If either the formal
      *> parameter or the corresponding argument is an object
      *> reference, the corresponding argument or formal ..."
      *> An object reference argument for an alphanumeric formal is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJARG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       M-P.
           CALL "OBJSUB2" AS NESTED USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJSUB2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
       S-P.
           GOBACK.
       END PROGRAM OBJSUB2.
       END PROGRAM OBJARG2.
