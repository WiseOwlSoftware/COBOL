      *>--- conformance-case
      *> id: semicolon-without-the-space-that-follows-it
      *> rules: [SR-8.3.5-2, 2014-SR-8.3.2-2, 2002-SR-8.3.2-2,
      *>    1985-SR-IV.4.2.1-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: semicolon-without-the-space-that-follows-it-control
      *> source-format: fixed
      *>---
      *> §2023:8.3.5 SR2, §2014:8.3.2 SR2 and §2002:8.3.2 SR2: "The
      *> COBOL characters comma and semicolon, immediately followed by
      *> a space, are separators"; §1985:IV.4.2.1 SR2 says the same of
      *> the punctuation characters. The semicolon of the marked line
      *> has no space after it, so it is no separator, and no format
      *> holds it there.
      *> Fails if a semicolon separates whatever follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEMGLUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X VALUE "5".
       01 M PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE "1" TO N;M.
           DISPLAY N M.
           STOP RUN.
