*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb24-length-two-operands
*> rules: [FMT-15.50.2]
*> portable: unverified
*>---
      *> FUNCTION LENGTH takes argument-1 and, optionally, the PHYSICAL keyword (15.50.2). TWO operands is not a
      *> form the general format admits. Consuming PHYSICAL as a keyword must not degrade into accepting anything.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB24LEN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION LENGTH(A B)
           STOP RUN.
*>--- test
*> id: pb4308-length-physical-below-2014
*> rules: [FMT-15.50.2]
*> portable: unverified
*>---
      *> The control of pb4308_length_physical_2014 (kb/Work PB4308). The printed 2002 format of FUNCTION LENGTH is
      *> ( argument-1 ); PHYSICAL joins it with 2014 (15.50.2: ( argument-1 [ PHYSICAL ] )), and below 2014 it is a
      *> user-defined word, so the phrase is refused by edition (COBOL0900) at 85 and 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4308LPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION LENGTH(S PHYSICAL)
           STOP RUN.
