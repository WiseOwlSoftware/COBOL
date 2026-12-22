      *>--- conformance-case
      *> id: pb8104-display-address-identifier
      *> rules: [SR-14.9.11.3-1, 2002-SR-14.8.10.2-1, 2014-SR-14.9.10.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> An address-identifier is an identifier (format 9) and "creates a
      *> unique data item of class pointer" (2002:8.4.2.11.3 GR1,
      *> 2014:8.4.2.11.3 GR1, 2023:8.4.3.11.4 GR1), so the statement's
      *> own rule decides (kb/Work PB8104).
      *> 2002:14.8.10.2 SR1, 2014:14.9.10.2 SR1 and 2023:14.9.11.3 SR1
      *> exclude class index, object and pointer from identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8104A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ADDRESS OF X
           STOP RUN.
