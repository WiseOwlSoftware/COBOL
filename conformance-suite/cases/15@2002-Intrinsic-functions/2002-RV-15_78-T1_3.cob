      *>--- conformance-case
      *> id: 2002-RV-15_78-T1_3
      *> rules: [2002-RV-15.47-T1.5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> MAX of national arguments is national (§2002:15.47 Table 1 row
      *> 5): the length of N"CD" is 2 national positions; a length
      *> counted in bytes is greater.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-L PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE W-L = FUNCTION LENGTH(FUNCTION MAX(N"AB" N"CD"))
           IF W-L = 2
               DISPLAY "MAX NATIONAL OK"
           ELSE
               DISPLAY "MAX NATIONAL BAD"
           END-IF
           STOP RUN.
