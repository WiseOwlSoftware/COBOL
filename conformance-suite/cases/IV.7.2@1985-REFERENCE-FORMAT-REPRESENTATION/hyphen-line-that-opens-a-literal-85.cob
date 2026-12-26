      *>--- conformance-case
      *> id: hyphen-line-that-opens-a-literal-85
      *> rules: [1985-SR-IV.7.2.2-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.7.2.2: "A hyphen in the indicator area of a line
      *> indicates that the first nonblank character in area B of
      *> the current line is the successor of the last nonblank
      *> character of the preceding line". The quotation mark is
      *> dropped only "if the continued line contains a nonnumeric
      *> literal without closing quotation mark". The line that ends
      *> in a left parenthesis has no literal, so the quotation mark
      *> after the hyphen is the successor of the parenthesis and
      *> opens the literal "B". A compiler that takes each such mark
      *> for the rest of a literal reads (B" = A) and refuses the
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133HYPQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           IF (
      -    "B" = A) DISPLAY "OPENS".
           STOP RUN.
