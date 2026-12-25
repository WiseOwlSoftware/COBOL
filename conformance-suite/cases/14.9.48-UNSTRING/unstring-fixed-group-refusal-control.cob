      *>--- conformance-case
      *> id: unstring-fixed-group-refusal-control
      *> rules: [SR-14.9.48.3-10, 2014-SR-14.9.44.2-10]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The legal twin of an UNSTRING operand that is a
      *> variable-length group (ISO 14.9.48.3 SR10): every group
      *> operand has a fixed length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4UNVOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V.
          05 VD PIC X DYNAMIC LENGTH LIMIT 8.
       01 F.
          05 FD1 PIC X VALUE ",".
       01 S PIC X(8) VALUE "AB,CD,EF".
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING F INTO A.
           UNSTRING S DELIMITED BY "," OR F INTO A B.
           UNSTRING S DELIMITED BY F INTO A B.
           UNSTRING S DELIMITED BY ","
               INTO A DELIMITER IN F.
           UNSTRING S DELIMITED BY "," INTO F B.
           UNSTRING S DELIMITED BY "," INTO A B.
           DISPLAY A "|" B.
           STOP RUN.
