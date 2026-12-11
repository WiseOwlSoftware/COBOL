*>--- conformance-case
*> id: pb6488-s3-inspect-zero-length-literal-2002
*> rules: [SR-14.9.22.3-3]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S3: the 2002 counterpart of pb1127-inspect-zero-length-literal, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> kb/Work PB1127 - ISO 14.9.22.3 SR3 (cite.py --check 14.9.22.3 "shall not be a zero-length literal" -> OK 3):
      *> "Literal-1, literal-2, literal-3, literal-4, or literal-5 shall not be a zero-length literal." A
      *> zero-length TALLYING literal-1 compared against nothing and counted zero; the same screen covers
      *> every literal position. Expected: COBOL1757 (statement-operand-rule) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S3X04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT X TALLYING N FOR ALL ""
           DISPLAY N
           STOP RUN.
