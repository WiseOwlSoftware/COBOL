      *>--- conformance-case
      *> id: 2014-GR-14_9_46_3-7-subscripted
      *> rules: [2014-GR-14.9.46.3-7]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.46.3 GR7 a). The control: the subscript
      *> specifies the occurrence that the VALIDATE statement
      *> processes, so the DESTINATION move of stage two takes
      *> occurrence 2, BB. Fails if another occurrence, or every
      *> one, is processed (AA or CC).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSUBOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  X PIC XX OCCURS 3 DESTINATION IS O.
       01  O PIC XX VALUE "..".
       PROCEDURE DIVISION.
       M1.
           MOVE "AABBCC" TO TBL
           VALIDATE X (2)
           DISPLAY "O=" O
           STOP RUN.
