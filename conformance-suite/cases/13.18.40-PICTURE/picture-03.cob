      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5118-repeat-after-cr-85
      *> rules: [SR-13.18.40.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5118 - 1985:VI.5.9.4 GR7: "An unsigned nonzero integer which is enclosed in parentheses
      *> following the symbols 'A', ',', 'X', '9', 'P', 'Z', '*', 'B', '/', '0', '+', '-', or the currency symbol
      *> indicates the number of consecutive occurrences of the symbol" (cite.py: OK).
      *> CR is not in the list, so CR(1) is not a COBOL-85 character-string: refused COBOL7078.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5118RC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-ITEM PIC 9(3)CR(1).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: pb5118-repeat-after-s-85
      *> rules: [SR-13.18.40.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5118 - 1985:VI.5.9.4 GR7: "An unsigned nonzero integer which is enclosed in parentheses
      *> following the symbols 'A', ',', 'X', '9', 'P', 'Z', '*', 'B', '/', '0', '+', '-', or the currency symbol
      *> indicates the number of consecutive occurrences of the symbol" (cite.py: OK).
      *> S is not in the list, so S(1) is not a COBOL-85 character-string: refused COBOL7078.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5118RS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-ITEM PIC S(1)9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: pb5118-repeat-after-v-85
      *> rules: [SR-13.18.40.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5118 - 1985:VI.5.9.4 GR7: "An unsigned nonzero integer which is enclosed in parentheses
      *> following the symbols 'A', ',', 'X', '9', 'P', 'Z', '*', 'B', '/', '0', '+', '-', or the currency symbol
      *> indicates the number of consecutive occurrences of the symbol" (cite.py: OK).
      *> V is not in the list, so V(1) is not a COBOL-85 character-string: refused COBOL7078.
      *> conformance:pb5118-repeat-after-any-symbol is the accepted side from COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5118RV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-ITEM PIC 9(3)V(1)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: pb569_picture_trailing_symbol_last
      *> rules: [SR-13.18.40.3-7]
      *> accept: [85]
      *>---
      *> kb/Work PB569 - ISO 13.18.40.3 SR7: "If the symbol ',' or the symbol '.' is the last symbol of
      *> character-string-1, the PICTURE clause shall be the last clause of the data description entry
      *> and shall be followed immediately (without an intervening separator space) by the separator
      *> period." This is the POSITIVE half - every legal shape binds. The negatives are
      *> negative/pb569-picture-comma-not-last and negative/pb569-picture-period-not-last.
      *> EXPECTED, from the rules (not measured):
      *>   E1 PIC 999,.  - the ',' is the last picture symbol (a simple-insertion comma, 13.18.40.5)
      *>                   and the separator period follows it: MOVE 12 -> 012,
      *>   E2 USAGE DISPLAY PIC 999,. - the same, with PICTURE the LAST of two clauses: MOVE 5 -> 005,
      *>   E3 PIC 999..  - the first '.' is the decimal point (the last symbol), the second the
      *>                   separator period: MOVE 12 -> 012.
      *>   E4 PIC 999, VALUE ZERO. - ',' followed by a space is a SEPARATOR (8.3.5 rule 2), not a
      *>                   picture symbol, so character-string-1 is 999 (numeric) and SR7 does not
      *>                   apply: 000, shown "  0"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB569P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC 999,.
       01 E2 USAGE DISPLAY PIC 999,.
       01 E3 PIC 999..
       01 E4 PIC 999, VALUE ZERO.
       01  E4-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 12 TO E1 E3
           MOVE 5 TO E2
           MOVE E4 TO E4-E
           DISPLAY "E1=[" E1 "] E2=[" E2 "] E3=[" E3 "] E4=[" E4-E "]"
           EXIT PROGRAM.
       END PROGRAM PB569P1.
