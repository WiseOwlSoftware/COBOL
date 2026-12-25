      *>--- conformance-case
      *> id: comma-without-the-space-that-follows-it-85
      *> rules: [SR-8.3.5-2, 2014-SR-8.3.2-2, 2002-SR-8.3.2-2,
      *>    1985-SR-IV.4.2.1-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: comma-without-the-space-that-follows-it-85-control
      *>---
      *> §1985:IV.4.2.1 SR2: "the punctuation characters comma and
      *> semicolon, immediately followed by a space, are separators".
      *> §2002:8.3.2 SR2, §2014:8.3.2 SR2 and §2023:8.3.5 SR2 say the
      *> same of "The COBOL characters comma and semicolon".
      *> The comma of the marked line has no space after it, so it is
      *> no separator, and no format holds it there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMGLUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X VALUE "0".
       01 M PIC X VALUE "0".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE "1" TO N,M.
           DISPLAY N M.
           STOP RUN.
