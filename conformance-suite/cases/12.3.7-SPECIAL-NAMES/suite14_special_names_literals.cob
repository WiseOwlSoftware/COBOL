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
      *> belongs to CA. CM has a national literal of two characters
      *> without THROUGH, and both of them belong to it: only "when a
      *> THROUGH phrase is specified" shall a literal have one. The
      *> control of the cases that write a refused literal in one of
      *> these clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQKG8F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "D" "B" THRU "C"
           ALPHABET NL FOR NATIONAL IS N"D" N"B"
           CLASS CX IS "A" THRU "C"
           CLASS CN FOR NATIONAL IS N"A" THRU N"C"
           CLASS CM FOR NATIONAL IS N"AB"
           CLASS CA IS 1 IN AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "B".
       01 Y PIC X VALUE "D".
       01 N PIC N VALUE N"B".
       01 M PIC N VALUE N"A".
       01 O PIC N VALUE N"C".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X IS CX DISPLAY "X IN CX" ELSE DISPLAY "X OUT" END-IF
           IF Y IS CX DISPLAY "Y IN CX" ELSE DISPLAY "Y OUT" END-IF
           IF N IS CN DISPLAY "N IN CN" ELSE DISPLAY "N OUT" END-IF
           IF X IS CA DISPLAY "X IN CA" ELSE DISPLAY "X NOT CA" END-IF
           IF Y IS CA DISPLAY "Y IN CA" ELSE DISPLAY "Y NOT CA" END-IF
           IF M IS CM DISPLAY "M IN CM" ELSE DISPLAY "M NOT CM" END-IF
           IF N IS CM DISPLAY "N IN CM" ELSE DISPLAY "N NOT CM" END-IF
           IF O IS CM DISPLAY "O IN CM" ELSE DISPLAY "O NOT CM" END-IF
           STOP RUN.
