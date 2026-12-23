      *>--- conformance-case
      *> id: SR-14_8_2_3_2-p2-not-pointer
      *> rules: [SR-14.8.2.3.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.3.2 (SR-14.8.2.3.2-p2): "If either the argument
      *> or the formal parameter is of class pointer, the
      *> corresponding formal parameter or argument ..."
      *> A data-pointer argument for an alphanumeric formal is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRNOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE POINTER.
       PROCEDURE DIVISION.
       M-P.
           CALL "PTRSUB3" AS NESTED USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRSUB3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
       S-P.
           GOBACK.
       END PROGRAM PTRSUB3.
       END PROGRAM PTRNOT.
