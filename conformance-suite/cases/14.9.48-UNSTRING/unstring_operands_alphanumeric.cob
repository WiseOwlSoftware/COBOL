      *>--- conformance-case
      *> id: unstring_operands_alphanumeric
      *> rules: [SR-14.9.48.3-2, 2002-SR-14.8.44.2-2,
      *>    2014-SR-14.9.44.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.44.2 SR2: "Identifier-1, identifier-2,
      *> identifier-3, and identifier-5 shall reference data items of
      *> category alphanumeric or national." The legal side with
      *> category alphanumeric: the sending item, both delimiters and
      *> the DELIMITER IN receivers are described PIC X.
      *>
      *> AB,CD;EF is split at the comma of identifier-2 and the
      *> semicolon of identifier-3; the third field ends with the item,
      *> so its delimiter receiver is filled with spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(8) VALUE "AB,CD;EF".
       01  D1 PIC X VALUE ",".
       01  D2 PIC X VALUE ";".
       01  R1 PIC X(3).
       01  R2 PIC X(3).
       01  R3 PIC X(3).
       01  I1 PIC X VALUE "?".
       01  I2 PIC X VALUE "?".
       01  I3 PIC X VALUE "?".
       PROCEDURE DIVISION.
       MAIN-P.
           UNSTRING S DELIMITED BY D1 OR D2
               INTO R1 DELIMITER IN I1
                    R2 DELIMITER IN I2
                    R3 DELIMITER IN I3.
           DISPLAY "[" R1 "][" I1 "]".
           DISPLAY "[" R2 "][" I2 "]".
           DISPLAY "[" R3 "][" I3 "]".
           STOP RUN.
