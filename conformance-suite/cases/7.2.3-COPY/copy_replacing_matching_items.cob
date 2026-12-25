      *>--- conformance-case
      *> id: copy_replacing_matching_items
      *> rules: [GR-7.2.3.4-9,
      *>    2014-GR-7.2.2.3-10,
      *>    2002-GR-7.1.2.3-10,
      *>    FMT-7.2.3.2,
      *>    2014-FMT-7.2.2.1,
      *>    2002-FMT-7.1.2.1,
      *>    SR-7.2.3.3-1,
      *>    2014-SR-7.2.2.2-1,
      *>    2002-SR-7.1.2.2-1,
      *>    2002-SR-7.1.2.2-6,
      *>    SR-7.2.3.3-6,
      *>    2014-SR-7.2.2.2-6]
      *> accept: {from: 2002}
      *> files: [CPYMATCH.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.4 GR9 (§2014:7.2.2.3 GR10, §2002:7.1.2.3 GR10), the
      *> comparison of COPY REPLACING.
      *> Each line and the item of the rule it shows; the names and
      *> literals that a wrong comparison leaves give another line:
      *> 1, c) 1: the separator comma of the text is a single space, so
      *> the two words match (unmatched: xy).
      *> 2, c) 2: "Each operand and operator of a concatenation
      *> expression is a separate text-word"; the spaces beside the
      *> operator are one space (unmatched: AB).
      *> 3, c) 4: the content of "Q""R" is Q"R, the content of the
      *> literal between apostrophes (unmatched: Q"R).
      *> 4 and 5, b) and f): LEADING replaces the leftmost characters of
      *> the word alone, TRAILING the rightmost alone (both ends: a, c;
      *> the wrong end: b, d).
      *> 6, f): the matched characters are "deleted when partial-word-2
      *> consists of zero text-words"; DEL-W6 names no data item.
      *> 7, c) 5: "Each occurrence of a compiler directive line is
      *> treated as a single space" (unmatched: 56).
      *> 8, c) 1: a separator semicolon of the text is a single space
      *> too (unmatched: st).
      *> 9, c) 4: the same for a national literal, N"P""Q" and N'P"Q'
      *> (unmatched: PQ is not equal to P"Q).
      *> 7 and 8 write a separator semicolon and a separator comma in
      *> pseudo-text-1 where the text has another separator; c) 1 makes
      *> each of them a single space too.
      *> 10, c) 2: one operand of a concatenation expression matches
      *> alone (one text-word for the expression: DC).
      *> 11, c) 3: "each lowercase letter is equivalent to its
      *> corresponding uppercase letter" in a word (unmatched: none).
      *> 12 and 13, c) 3: "Except when used in the non-hexadecimal
      *> formats of alphanumeric and national literals": "abc" is not
      *> "ABC" (folded: xyzxyz), N"ab" is not N"AB" (folded: changed).
      *> 14, f): "The library text-word immediately following the
      *> rightmost text-word that participated in the match is then
      *> considered as the leftmost text-word", so the PB that replaces
      *> PA is not compared again (compared again: cc).
      *> 16, f): after a match the comparison starts again with the
      *> first operand: PB matches the last operand and the PA behind
      *> it the one before (a cycle that goes on with the next operand
      *> after a match: ca).
      *> 17, b): a partial word matches the leftmost (LEADING) or the
      *> rightmost (TRAILING) characters alone; LX stands last in LA-LX
      *> and TX first in TX-TB, so neither is replaced (else: ac).
      *> 18, c) 3: the equivalence holds for a partial word too: px-
      *> matches the leftmost characters of PX-LX (unmatched: 0).
      *> 19, c) 3: a hexadecimal format is not excepted, so NX"004a"
      *> matches NX"004A" (unmatched: the content is the character of
      *> that code and not z).
      *> 20, b): partial-word-1 may be as long as the text-word, "an
      *> equal number of contiguous characters": WW1 and WW2 name no
      *> data item and are replaced as a whole, by LEADING and by
      *> TRAILING.
      *> 21, e) and f): the operand X1 Y1 fails at the second X1, and
      *> "The next successive library text-word is then considered as
      *> the leftmost library text-word", so the second X1 with Y1
      *> matches (all the compared words stepped over: xxy).
      *> 15, SR1: a COPY statement is no part of a literal; the
      *> characters stay as they are.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYMATCHP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1 PIC X VALUE "x".
       01 Y1 PIC X VALUE "y".
       01 LX-LX PIC X VALUE "0".
       01 LA-LX PIC X VALUE "p".
       01 LA-LA PIC X VALUE "a".
       01 LX-LA PIC X VALUE "b".
       01 TX-TX PIC X VALUE "0".
       01 TX-TB PIC X VALUE "q".
       01 TB-TB PIC X VALUE "c".
       01 TB-TX PIC X VALUE "d".
       01 W6 PIC X VALUE "w".
       01 K5 PIC X VALUE "5".
       01 K6 PIC X VALUE "6".
       01 S1 PIC X VALUE "s".
       01 T1 PIC X VALUE "t".
       01 PQ PIC X(2) VALUE "pq".
       01 AA-W PIC X(4) VALUE "none".
       01 NAB PIC N(2) VALUE N"ab".
       01 PA PIC X VALUE "a".
       01 PB PIC X VALUE "b".
       01 PC PIC X VALUE "c".
       01 PX-LX PIC X VALUE "0".
       01 NJ PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYMATCH REPLACING
               ==X1 Y1== BY =="joined"==
               =="A" & "B"== BY =="ab"==
               =='Q"R'== BY =="qr"==
               LEADING ==LX== BY ==LA==
               TRAILING ==TX== BY ==TB==
               LEADING ==DEL-== BY ====
               ==K5; K6== BY =="five-six"==
               ==S1, T1== BY =="semicolon"==
               ==N'P"Q'== BY =="pq"==
               =="C"== BY =="c"==
               ==AA-W== BY =="word"==
               =="ABC"== BY =="xyz"==
               ==N"AB"== BY ==N"zz"==
               ==PA== BY ==PB==
               ==PB== BY ==PC==
               LEADING ==px-== BY ==LA-==
               ==NX"004a"== BY ==N"z"==
               LEADING ==WW1== BY ==W6==
               TRAILING ==WW2== BY ==K5==.
           DISPLAY "15 " "COPY CPYMATCH. END".
           STOP RUN.
