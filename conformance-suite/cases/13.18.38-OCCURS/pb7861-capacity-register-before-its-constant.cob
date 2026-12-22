      *>--- conformance-case
      *> id: pb7861-capacity-register-before-its-constant
      *> rules: [SR-13.18.38.3-30, 2014-SR-13.18.38.2-30]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7861. As
      *> pb7861-capacity-register-named-like-a-constant with the
      *> constant entry written after the table: the rule speaks of the
      *> source element, not of the order of its entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7861B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAPS FROM 2 TO 9.
       01 CAPS CONSTANT AS 7.
       PROCEDURE DIVISION.
           DISPLAY CAPS.
           STOP RUN.
