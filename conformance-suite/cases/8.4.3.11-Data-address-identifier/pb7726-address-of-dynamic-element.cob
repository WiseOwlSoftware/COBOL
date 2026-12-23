      *>--- conformance-case
      *> id: pb7726-address-of-dynamic-element
      *> rules: [SR-8.4.3.11.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ADDRESS OF does not take an item of a dynamic-capacity table
      *> (§2014:8.4.2.11.2 SR7, §2023:8.4.3.11.3 SR6). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 5.
             10 E PIC X.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF E(1).
           STOP RUN.
