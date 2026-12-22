      *>--- conformance-case
      *> id: pb7385-copy-numeric-literal
      *> rules: [SR-7.2.3.3-5, 2014-SR-7.2.2.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7385 - COPY 123 names no library text. From 2002 the
      *> format admits literal-1 beside text-name-1, so 123 is a numeric
      *> literal (8.3.3.3.2), and 7.2.3.3 SR5: "Literal-1 and literal-2
      *> shall be alphanumeric literals". At 1985 text-name-1 is a
      *> user-defined word (IV.4.2.2.1.1), which "must contain at least one
      *> alphabetic character". COBOL2450 at every edition, and no library
      *> is searched (the compiler reported "copybook '123' not found").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7385CN.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COPY 123.
           DISPLAY "X"
           STOP RUN.
