      *>--- conformance-case
      *> id: pb7028_identifier_forms_85
      *> rules: [1985-FMT-IV.4.3.8.5.2, 1985-SR-IV.4.3.8.5.3-1,
      *>    1985-GR-IV.6.4.1.2-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: identifier format 2 (§1985:IV.4.3.8.5.2): a
      *> data-name with qualifiers (IN or OF, repeated), subscripts
      *> and a reference-modifier, each in the order of the format.
      *> §1985:IV.4.3.8.5.3 SR1 (cite.py: OK): "The words IN and OF
      *> are equivalent." §1985:IV.6.4.1.2 p5 (cite.py: OK): "The term
      *> 'identifier' is defined as the word or words necessary to
      *> make unique reference to a data item." §1985:IV.4.3.8.5.1
      *> (cite.py: OK): "When a data item other than a function is
      *> being referenced, identifier is a term used to reflect that a
      *> data-name, if not unique in a program, must be followed by a
      *> syntactically correct combination of qualifiers, subscripts,
      *> or reference modifiers necessary for uniqueness of
      *> reference."
      *> NM names two items, the elementary item NM of each element of
      *> the table GRP of REC (four characters; the table holds ABCD
      *> and WXYZ) and the item NM of REC2 (holding KLMN), so every
      *> reference needs the qualifier.
      *> Derivation: A: NM OF GRP (2) is the NM of the second element,
      *> WXYZ. B: NM IN GRP (1) (2:2) takes the second and third
      *> characters of the first element's NM, BC. C: NM OF GRP OF REC
      *> (2) (4:1) is the fourth character of the second NM, Z (two
      *> qualifiers, subscript, reference modifier). D: NM OF REC2 is
      *> KLMN.
      *> How it can fail: a compiler that applies the reference
      *> modifier before the subscript, treats IN and OF differently
      *> or applies the subscript to the wrong qualifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028IDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-V PIC X(8) VALUE "ABCDWXYZ".
       01  REC REDEFINES REC-V.
           05  GRP OCCURS 2 TIMES.
               10  NM PIC X(4).
       01  REC2.
           05  NM PIC X(4) VALUE "KLMN".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A " NM OF GRP (2).
           DISPLAY "B " NM IN GRP (1) (2:2).
           DISPLAY "C " NM OF GRP OF REC (2) (4:1).
           DISPLAY "D " NM OF REC2.
           STOP RUN.
