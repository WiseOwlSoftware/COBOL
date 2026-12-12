*>--- conformance-case
*> id: pb6488-s3-string-all-literal-2002
*> rules: []
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S3: the 2002 counterpart of pb1029-string-all-literal, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> kb/Work PB1029 - ISO 14.9.43.3 SR2: "Literal-1 or literal-2 shall not be a figurative
      *> constant that begins with the word ALL." The refusal was bound as an operand error node
      *> WITHOUT a diagnostic: the program compiled clean and aborted the run unit with
      *> NotImplementedCobolFeatureException when the STRING was reached. Expected: COBOL1757
      *> (statement-operand-rule) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S3X19.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(10).
       PROCEDURE DIVISION.
           STRING ALL "AB" DELIMITED BY SIZE INTO WS-A
           END-STRING
           DISPLAY WS-A
           STOP RUN.
