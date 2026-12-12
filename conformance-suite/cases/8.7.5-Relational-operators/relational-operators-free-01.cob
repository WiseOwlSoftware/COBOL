*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1034-directive-not-gteq
*> rules: [FMT-8.7.5.1]
*> portable: unverified
*>---
      *> kb/Work PB1034, the compile-time lane of the one operator rule. ISO 1989:2023 7.3.8.2 SR1 a) makes a
      *> constant-conditional relation "formed according to the rules in 8.8.4.2", and 8.8.4.2.2 Format 1 prints no
      *> `NOT >=` (rendered page PDF p217). `>>IF X NOT >= 3` used to be accepted and took the ELSE branch; it is now
      *> refused in the directive stage like any other malformed constant-conditional expression.
      *>   cite.py --check 7.3.8.2 "The condition shall be formed according to the rules in 8.8.4.2, Simple
      *>     relation conditions." -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1034NEG7.
       PROCEDURE DIVISION.
       MAIN.
       >>IF 5 NOT >= 3
           DISPLAY "SELECTED".
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1034-not-less-or-equal-words
*> rules: [FMT-8.7.5.1]
*> portable: unverified
*>---
      *> kb/Work PB1034. ISO 1989:2023 8.8.4.2.2 Format 1: `IS LESS THAN OR EQUAL TO` has no [NOT] bracket
      *> (rendered page PDF p217), so NOT LESS THAN OR EQUAL TO is no alternative - the sibling of
      *> pb1034-not-greater-or-equal-words. (The START form is pb333-start-not-or-equal-operator.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1034NEG4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           IF A NOT LESS THAN OR EQUAL TO B
               DISPLAY "GT"
           ELSE
               DISPLAY "LE"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1034-not-lteq
*> rules: [FMT-8.7.5.1]
*> portable: unverified
*>---
      *> kb/Work PB1034. ISO 1989:2023 8.8.4.2.2 Format 1: IS <= carries no [NOT] (rendered page PDF p217), so
      *> `NOT <=` is no alternative of the format - the sibling of pb1034-not-gteq on the other OR-EQUAL symbol.
      *> The standard spells that comparison IS > (or IS GREATER THAN). Written without the optional IS, `A NOT`
      *> ends the condition at the bare operand A and the NOT starts no statement; the closed condition's own
      *> parse takes the NOT and dies at <=, where the parse error is reported (COBOL0001), as it is with IS
      *> (pb1034-not-gteq). The IF's statement is present, so this is no missing imperative-statement:
      *> COBOL2072 used to claim one here (kb/Work PB3832).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1034NEG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           IF A NOT <= B
               DISPLAY "GT"
           ELSE
               DISPLAY "LE"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1034_cce_printed_relational_operators
*> rules: [FMT-8.7.5.1, SR-8.7.5.2-11]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1034, the compile-time lane. ISO 1989:2023 7.3.8.2 SR1 a): a constant-conditional relation "shall
      *> be formed according to the rules in 8.8.4.2" - its operators are 8.8.4.2.2 Format 1's (rendered page PDF
      *> p217), each with its NOT part of the printed alternative, and the directive's own prefix (`IS NOT` before the
      *> operator) is not a second way to write it. Each >>IF below selects its DISPLAY only when the relation of the
      *> literals is true; the expected lines are derived from the integers alone:
      *>   5 > 3 true C1 | 5 NOT > 3 false | 5 NOT = 3 true C3 | 5 IS NOT EQUAL TO 5 false | 5 <> 3 true C5
      *>   5 >= 5 true C6 | 5 <= 4 false | 3 NOT < 5 false | 5 NOT < 3 true C8
      *>   cite.py --check 7.3.8.2 "The condition shall be formed according to the rules in 8.8.4.2, Simple
      *>     relation conditions." -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1034CCEP.
       PROCEDURE DIVISION.
       MAIN.
       >>IF 5 > 3
           DISPLAY "C1".
       >>END-IF
       >>IF 5 NOT > 3
           DISPLAY "C2".
       >>END-IF
       >>IF 5 NOT = 3
           DISPLAY "C3".
       >>END-IF
       >>IF 5 IS NOT EQUAL TO 5
           DISPLAY "C4".
       >>END-IF
       >>IF 5 <> 3
           DISPLAY "C5".
       >>END-IF
       >>IF 5 >= 5
           DISPLAY "C6".
       >>END-IF
       >>IF 5 <= 4
           DISPLAY "C7".
       >>END-IF
       >>IF 3 NOT < 5
           DISPLAY "C7B".
       >>END-IF
       >>IF 5 NOT < 3
           DISPLAY "C8".
       >>END-IF
           GOBACK.
END PROGRAM PB1034CCEP.
*>--- test
*> id: pb1034_is_not_equal_symbol
*> rules: [FMT-8.7.5.1, SR-8.7.5.2-11]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1034 (the `<>` half of 85/pb1034_printed_relational_operator_set), moved to its introducing
      *> edition: `<>` is a COBOL-2014 relational operator (VCR row 7.26, kb/Work PB1459, PB3604; COBOL0900 below
      *> 2014, so COBOL-85 and COBOL-2002 cannot carry it). ISO 1989:2023 8.8.4.2.2 Format 1 prints the alternative `IS <>`
      *> with IS (not underlined, optional) and WITHOUT the NOT bracket that the first six alternatives carry,
      *> so `IS <>` is the whole printed spelling.
      *>   cite.py --check 8.8.4.2.2 "IS" -> OK (General format, Format 1)
      *>   cite.py --check 8.8.4.2.4 "For operands whose class is numeric, a comparison is made with respect to
      *>     the algebraic value of the operands" -> OK
      *> A = 5, B = 3, C = 5. 5 and 3 differ, so A IS <> B is true; 5 and 5 are equal, so A IS <> C is false;
      *> the omitted IS spelling `A <> B` agrees with the printed one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1034ISNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       01 C PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           IF A IS <> B DISPLAY "01T" ELSE DISPLAY "01F".
           IF A IS <> C DISPLAY "02T" ELSE DISPLAY "02F".
           IF A <> B DISPLAY "03T" ELSE DISPLAY "03F".
           GOBACK.
END PROGRAM PB1034ISNE.
*>--- test
*> id: pb1034-not-greater-or-equal-words
*> rules: [SR-8.7.5.2-2, FMT-8.7.5.1]
*> portable: unverified
*>---
      *> kb/Work PB1034. ISO 1989:2023 8.8.4.2.2 Format 1: `IS GREATER THAN OR EQUAL TO` has no [NOT] bracket
      *> (rendered page PDF p217), so NOT GREATER THAN OR EQUAL TO is the word-form twin of `NOT >=` and equally
      *> no alternative. (`NOT GREATER THAN` IS printed: IS [NOT] GREATER THAN.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1034NEG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           IF A NOT GREATER THAN OR EQUAL TO B
               DISPLAY "LT"
           ELSE
               DISPLAY "GE"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1034-equal-than
*> rules: [SR-8.7.5.2-2, FMT-8.7.5.1, FMT-8.8.4.2.2]
*> portable: unverified
*>---
      *> kb/Work PB1034. ISO 1989:2023 8.8.4.2.2 Format 1 prints IS [NOT] EQUAL TO: EQUAL's optional word is TO,
      *> never THAN (the underlined words are EQUAL; IS and TO are the optional ones). `EQUAL THAN` is in no
      *> format. The operator rule used to admit it beside EQUAL TO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1034NEG5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           IF A EQUAL THAN B
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1034-not-gteq
*> rules: [SR-8.7.5.2-2, FMT-8.7.5.1, FMT-8.8.4.2.2]
*> portable: unverified
*>---
      *> kb/Work PB1034. ISO 1989:2023 8.8.4.2.2 Format 1 (rendered page PDF p217, printed 187) brackets [NOT] on
      *> GREATER THAN, >, LESS THAN, <, EQUAL TO and = ONLY; IS >= carries no NOT, so `NOT >=` is no alternative of
      *> the format. The compiler used to accept it and fold it into `<`, so `IF A NOT >= B` compiled and ran in
      *> every edition. The operator rule now has the printed alternatives and nothing else, so the program does
      *> not parse (COBOL0001) - at every edition, because no edition prints the spelling.
      *>   cite.py --check 8.8.4.2.2 "Figure notes (relation condition Format 1 (General-relation) syntax diagram)"
      *>     -> OK (the figure note of the rendered diagram)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1034NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           IF A IS NOT >= B
               DISPLAY "LT"
           ELSE
               DISPLAY "GE"
           END-IF
           STOP RUN.
