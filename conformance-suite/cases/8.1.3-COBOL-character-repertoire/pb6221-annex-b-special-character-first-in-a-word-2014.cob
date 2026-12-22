*>--- conformance-case
*> id: pb6221-annex-b-special-character-first-in-a-word-2014
*> rules: [GR-8.1.3.2-4, 2014-GR-8.1.2.1-4, 2014-GR-B.3.1-T1.58]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6221 - §2014:8.1.2.1 GR4b: "Characters identified as special characters in Annex B shall not be
      *> written as the first or last character of a user-defined word." U+00B5 MICRO SIGN is a special character of
      *> the 2014 Annex B (B.3.1), so at COBOL 2014 a word may not begin with it. Sibling of the last-place negative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6221F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 µX PIC X(3) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY µX.
           STOP RUN.
