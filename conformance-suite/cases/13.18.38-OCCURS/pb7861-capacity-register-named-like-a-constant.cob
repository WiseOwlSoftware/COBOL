      *>--- conformance-case
      *> id: pb7861-capacity-register-named-like-a-constant
      *> rules: [SR-13.18.38.3-30, 2014-SR-13.18.38.2-30]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7861. "Data-name-3 shall not be defined elsewhere in
      *> the source element" (2014 13.18.38.2 SR30, 2023 13.18.38.3
      *> SR30). CAPS is the constant-name of an entry of the same
      *> source element, so the CAPACITY phrase is refused; a reference
      *> to CAPS would otherwise yield the constant 7 and never the
      *> capacity. The control is
      *> pb7861_capacity_register_hides_global_constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAPCON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T PIC X OCCURS DYNAMIC CAPACITY IN CAPS FROM 1 TO 9.
       01 CAPS CONSTANT AS 5.
       01 ED PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE CAPS TO ED.
           DISPLAY ED.
           STOP RUN.
