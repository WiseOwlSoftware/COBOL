      *>--- conformance-case
      *> id: word-differs-from-quoted-literal-85
      *> rules: [1985-GR-III.2-L4.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:III.2, Text Word, item 2: a text word is "A literal
      *> including, in the case of nonnumeric literals, the opening
      *> quotation mark and the closing quotation mark which bound the
      *> literal." So the word TAG and the literal "TAG" are different
      *> text words: ==TAG== replaces the data-name and leaves the
      *> literal, and =="WRD"== replaces the literal and leaves the
      *> data-name WRD.
      *> Expected: the item OTHR, the literal "TAG", the item WRD and
      *> the literal "LIT".
      *> Fails if a literal is compared by its content without the
      *> quotation marks: OTHR or 333 stands for a literal then.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRDLIT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAG PIC X(3) VALUE "111".
       01  OTHR PIC X(3) VALUE "222".
       01  WRD PIC X(3) VALUE "333".
       REPLACE ==TAG== BY ==OTHR== =="WRD"== BY =="LIT"==.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY TAG " " "TAG" " " WRD " " "WRD".
           STOP RUN.
