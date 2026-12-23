      *>--- conformance-case
      *> id: pb8104-unstring-address-identifier
      *> rules: [SR-14.9.48.3-2, 2002-SR-14.8.44.2-2, 2014-SR-14.9.44.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> An address-identifier is an identifier (format 9) and "creates a
      *> unique data item of class pointer" (2002:8.4.2.11.3 GR1,
      *> 2014:8.4.2.11.3 GR1, 2023:8.4.3.11.4 GR1), so the statement's
      *> own rule decides (kb/Work PB8104).
      *> 2002:14.8.44.2 SR2, 2014:14.9.44.2 SR2 and 2023:14.9.48.3 SR2
      *> ask category alphanumeric or national of identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8104D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       01 S PIC X(8) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING ADDRESS OF X DELIMITED BY "B" INTO S
           STOP RUN.
