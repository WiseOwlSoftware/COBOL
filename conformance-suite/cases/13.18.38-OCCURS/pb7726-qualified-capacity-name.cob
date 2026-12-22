      *>--- conformance-case
      *> id: pb7726-qualified-capacity-name
      *> rules: [SR-13.18.38.3-30]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The CAPACITY phrase defines its data-name, which is written
      *> unqualified (§2014:13.18.38.2 SR30, §2023:13.18.38.3 SR30).
      *> (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T OCCURS DYNAMIC CAPACITY IN C OF G FROM 1 TO 5.
             10 E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
