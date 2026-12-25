      *>--- conformance-case
      *> id: unstring-variable-group-second-delimiter
      *> rules: [SR-14.9.48.3-10, 2014-SR-14.9.44.2-10]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: unstring-fixed-group-refusal-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> ISO 14.9.48.3 SR10: "Identifier-1, identifier-2, identifier-3,
      *> identifier-4 or identifier-5, shall not reference a
      *> variable-length group." The marked line breaks it:
      *> identifier-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4UNVD2.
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
<<         UNSTRING S DELIMITED BY "," OR V INTO A B.
           UNSTRING S DELIMITED BY F INTO A B.
           UNSTRING S DELIMITED BY ","
               INTO A DELIMITER IN F.
           UNSTRING S DELIMITED BY "," INTO F B.
           UNSTRING S DELIMITED BY "," INTO A B.
           DISPLAY A "|" B.
           STOP RUN.
