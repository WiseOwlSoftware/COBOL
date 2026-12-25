      *>--- conformance-case
      *> id: directive_in_library_text_not_replaced
      *> rules: [GR-7.3.4-1, 2014-GR-7.3.3-1, 2002-GR-7.2.3-1]
      *> accept: {from: 2002}
      *> files: [P3BDIR.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.4 GR1 (§2014:7.3.3 GR1, §2002:7.2.3 GR1): a compiler
      *> directive line "is not affected by the replacing action of a
      *> COPY statement or a REPLACE statement". The library text has
      *> the text-word 1 twice: in a DEFINE directive, which keeps it,
      *> and in a MOVE statement, where the COPY statement replaces it
      *> by 3.
      *> Fails if the REPLACING phrase changes the words of the
      *> directive line, or if it does not act on the library text at
      *> all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY P3BDIR REPLACING ==1== BY ==3==.
           IF W = 3 DISPLAY "TEXT REPLACED" ELSE DISPLAY "WRONG" END-IF.
       >>IF VV = 1
           DISPLAY "KEPT"
       >>ELSE
           DISPLAY "REPLACED"
       >>END-IF
           STOP RUN.
