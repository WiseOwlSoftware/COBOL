      *>--- conformance-case
      *> id: SR-14_8_2_3_2-p2
      *> rules: [SR-14.8.2.3.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.3.2 (SR-14.8.2.3.2-p2): "If either the argument
      *> or the formal parameter is of class pointer, the
      *> corresponding formal parameter or argument ..."
      *> A data-pointer argument for a program-pointer formal is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRCAT-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE POINTER.
       PROCEDURE DIVISION.
       M-P.
           CALL "PTRSUB" AS NESTED USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING L.
       S-P.
           GOBACK.
       END PROGRAM PTRSUB.
       END PROGRAM PTRCAT-F2.
