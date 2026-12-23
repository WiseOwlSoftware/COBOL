      *>--- conformance-case
      *> id: pb7940-data-pointer-content-program-pointer
      *> rules: [SR-14.8.2.3.3-p2, 2014-SR-14.8.1.2.2-p2,
      *>    2002-SR-14.7.1.2.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7940. The refusal beside the pointer pairs of
      *> pb7940_object_reference_content_and_value. No SET statement
      *> has a data pointer as the sending operand and a program
      *> pointer as the receiving one, so the BY CONTENT argument A
      *> does not conform to the formal parameter L (2023 14.8.2.3.3,
      *> 2014 14.8.1.2.2, 2002 14.7.1.2.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE POINTER.
       PROCEDURE DIVISION.
       M-P.
           CALL "PB7940PS" AS NESTED USING BY CONTENT A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940PS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING L.
       S-P.
           GOBACK.
       END PROGRAM PB7940PS.
       END PROGRAM PB7940P.
