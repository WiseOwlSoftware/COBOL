      *>--- conformance-case
      *> id: suite14_special_names_literals
      *> rules: [SR-12.3.7.3-11, 2014-SR-12.3.6.2-11,
      *>    2002-SR-12.2.6.2-11, SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR17b3: "Each noninteger literal shall be an
      *> alphanumeric literal."
      *> §2014:12.3.6.2 SR17b1: "When the IN phrase is specified,
      *> alphabet-name-4 shall reference an alphabet that defines an
      *> alphanumeric character set."
      *> ALPHABET and CLASS clauses with literals of the length and
      *> class the rules require. Ordinal 1 of AL is D, so D and not B
      *> belongs to CA. The control of the cases that write a refused
      *> literal in one of these clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQKG8F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "D" "B" THRU "C"
           ALPHABET NL FOR NATIONAL IS N"D" N"B"
           CLASS CX IS "A" THRU "C"
           CLASS CN FOR NATIONAL IS N"A" THRU N"C"
           CLASS CA IS 1 IN AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "B".
       01 Y PIC X VALUE "D".
       01 N PIC N VALUE N"B".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X IS CX DISPLAY "X IN CX" ELSE DISPLAY "X OUT" END-IF
           IF Y IS CX DISPLAY "Y IN CX" ELSE DISPLAY "Y OUT" END-IF
           IF N IS CN DISPLAY "N IN CN" ELSE DISPLAY "N OUT" END-IF
           IF X IS CA DISPLAY "X IN CA" ELSE DISPLAY "X NOT CA" END-IF
           IF Y IS CA DISPLAY "Y IN CA" ELSE DISPLAY "Y NOT CA" END-IF
           STOP RUN.
