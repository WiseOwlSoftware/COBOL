      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IV_4_3_8_2_2
      *> rules: [1985-FMT-IV.4.3.8.2.2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.2.2 (Subscripting). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDE" TO TBL.
           SET IX TO 2.
           DISPLAY ELEM (1).
           DISPLAY ELEM (N + 1).
           DISPLAY ELEM (IX + 3).
           DISPLAY ELEM (N - 1).
           EXIT PROGRAM.
       END PROGRAM SUBTST.
      *>--- test
      *> id: pb5564-subscripted-subscript-85
      *> rules: [1985-FMT-IV.4.3.8.2.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5564. §1985:IV.4.3.8.2.2 prints the subscript as integer-1, data-name-2
      *> [{+|-} integer-2] or index-name-1 [{+|-} integer-3]; §1985:IV.4.3.8.2.3 SR5:
      *> "Data-name-2 may be qualified and must be a numeric elementary item representing an
      *> integer", and §1985:III.2 says a 'data-name' "must not be reference-modified,
      *> subscripted, or qualified unless specifically permitted by the rules of the format".
      *> IE (2) is a subscripted data-name, so ELEM (IE (2)) is no 1985 subscript: it is the
      *> arithmetic-expression subscript of 2002. Expected: COBOL0900 at 85 at the subscript.
      *> Fails if data-name-2 is taken to be any data reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5564SS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 5 TIMES.
       01  IET.
           05  IE PIC 9 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDE" TO TBL.
           MOVE "123" TO IET.
           DISPLAY ELEM (IE (2)).
           STOP RUN.
      *>--- test
      *> id: pb5564-subscripted-subscript-plus-integer-85
      *> rules: [1985-FMT-IV.4.3.8.2.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5564. The data-name-2 [{+|-} integer-2] form of §1985:IV.4.3.8.2.2, whose
      *> data-name-2 "may be qualified" (§1985:IV.4.3.8.2.3 SR5) and so, by §1985:III.2, not
      *> subscripted. ELEM (IE (2) + 1) writes a subscripted data-name before + 1: the 2002
      *> arithmetic-expression subscript. Expected: COBOL0900 at 85. Fails if the + integer
      *> arm takes any data reference as data-name-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5564SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 5 TIMES.
       01  IET.
           05  IE PIC 9 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDE" TO TBL.
           MOVE "123" TO IET.
           DISPLAY ELEM (IE (2) + 1).
           STOP RUN.
      *>--- test
      *> id: pb5564_qualified_subscript_data_name_85
      *> rules: [1985-FMT-IV.4.3.8.2.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5564. §1985:IV.4.3.8.2.3 SR5: "Data-name-2 may be qualified and must be a
      *>   numeric elementary item representing an integer". K is declared twice, so each
      *>   subscript qualifies it: ELEM (K OF G1) is element 2, ELEM (K IN G2 + 1) element 4
      *>   and ELEM (K OF G1 - 1) element 1. Expected output: B, D, A. Fails if the subscript
      *>   gate, narrowed to refuse a subscripted data-name-2, also refuses a qualified one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5564QS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 5 TIMES.
       01  G1.
           05  K PIC 9 VALUE 2.
       01  G2.
           05  K PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDE" TO TBL.
           DISPLAY ELEM (K OF G1).
           DISPLAY ELEM (K IN G2 + 1).
           DISPLAY ELEM (K OF G1 - 1).
           EXIT PROGRAM.
       END PROGRAM PB5564QS.
