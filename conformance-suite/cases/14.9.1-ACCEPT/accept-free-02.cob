*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb139-accept-boolean-temporal
*> rules: [SR-14.9.1.3-3]
*> portable: unverified
*>---
      *> ISO 14.9.1.3 SR3: identifier-2 (the temporal receiver) shall not reference a data item of class
      *> boolean (kb/Work PB139).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB139N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4).
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT B FROM TIME
           STOP RUN.
*>--- test
*> id: pb139-accept-alphabetic-temporal
*> rules: [SR-14.9.1.3-3, GR-14.9.1.4-6]
*> portable: unverified
*>---
      *> ISO 14.9.1.3 SR3: identifier-2 (the temporal receiver) shall not reference a data item of class
      *> alphabetic. The device format (SR1) permits PIC A - only Format 2 screens it (kb/Work PB139).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB139N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC A(6).
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT A FROM DATE
           STOP RUN.
*>--- test
*> id: pb139-accept-vlg
*> rules: [SR-14.9.1.3-6]
*> portable: unverified
*>---
      *> ISO 14.9.1.3 SR6: neither identifier-1 nor identifier-2 shall reference a variable-length group
      *> (8.5.1.12 - a DYNAMIC LENGTH elementary item is subordinate). One predicate:
      *> ReferenceResolver.HasVariableLengthSubordinate (kb/Work PB139).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB139N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT G
           STOP RUN.
