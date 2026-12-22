      *>--- conformance-case
      *> id: pb7726-set-capacity-below-minimum
      *> rules: [SR-14.9.39.3-30]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The integer of SET capacity is not below the minimum capacity
      *> (§2014:14.9.35.2 SR30, §2023:14.9.39.3 SR30). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 5.
             10 E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET C TO -1.
           STOP RUN.
