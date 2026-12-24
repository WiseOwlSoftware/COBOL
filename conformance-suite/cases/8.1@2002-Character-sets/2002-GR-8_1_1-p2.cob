      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p2
      *> rules: [2002-GR-8.1.1-p2, 2014-GR-8.1.2.1-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.1.1 p2: "In source code, the content of alphanumeric
      *> and national literals, except for hexadecimal formats, may
      *> contain any characters in the computer's coded character set
      *> used for writing source code, consistent with the characters
      *> the implementor allows for the class of the literal". The
      *> literals hold letters of both cases and special characters of
      *> the COBOL character repertoire (§2002:8.1.2 Table 2), which
      *> are in every such set. They are displayed and compared.
      *> A compiler that changes the case of the letters in a literal,
      *> or drops or replaces a special character, displays another
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSET1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(12) VALUE "Mixed&:_case".
       PROCEDURE DIVISION.
           DISPLAY WS-TEXT
           IF WS-TEXT = "Mixed&:_case"
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           DISPLAY "a(b)c;d=e+f"
           STOP RUN.
