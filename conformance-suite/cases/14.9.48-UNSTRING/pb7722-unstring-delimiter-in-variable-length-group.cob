*>--- conformance-case
*> id: pb7722-unstring-delimiter-in-variable-length-group
*> rules: [SR-14.9.48.3-10, SR-8.5.1.12.1-p2, 2014-SR-14.9.44.2-10]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7722UC.
      *> 14.9.48.3 SR10 (2014 14.9.44.2 SR10): "Identifier-1, identifier-2, identifier-3,
      *> identifier-4 or identifier-5, shall not reference a variable-length group."  V2
      *> holds a dynamic-length elementary item, so it is one (8.5.1.12).  Here it is identifier-5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V2.
          05 VB PIC X(2) VALUE "ab".
          05 VD PIC X DYNAMIC LENGTH VALUE "q".
       01 X PIC X(6) VALUE "xab,cd".
       01 Y PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING X DELIMITED BY "," INTO Y DELIMITER IN V2.
           STOP RUN.
