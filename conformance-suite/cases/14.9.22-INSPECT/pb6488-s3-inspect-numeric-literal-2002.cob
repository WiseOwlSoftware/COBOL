*>--- conformance-case
*> id: pb6488-s3-inspect-numeric-literal-2002
*> rules: [SR-14.9.22.3-3]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S3: the 2002 counterpart of pb1029-inspect-numeric-literal, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> kb/Work PB1029 - ISO 14.9.22.3 SR3: "Each literal shall be an alphanumeric, boolean, or
      *> national literal." A numeric literal as the TALLYING FOR ALL operand was bound as an operand
      *> error node WITHOUT a diagnostic: the program compiled clean and aborted the run unit when the
      *> INSPECT was reached. Expected: COBOL1757 (statement-operand-rule) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S3X03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(10) VALUE "A1A1".
       01 WS-N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           INSPECT WS-A TALLYING WS-N FOR ALL 1
           DISPLAY WS-N
           STOP RUN.
