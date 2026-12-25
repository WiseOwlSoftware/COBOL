      *>--- conformance-case
      *> id: replace_matching_items
      *> rules: [GR-7.2.4.4-8,
      *>    2014-GR-7.2.3.3-8,
      *>    2002-GR-7.1.3.3-8,
      *>    SR-7.2.4.3-6,
      *>    2014-SR-7.2.3.2-6,
      *>    2002-SR-7.1.3.2-6,
      *>    2014-FMT-7.2.3.1,
      *>    2002-FMT-7.1.3.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.4 GR8 (§2014:7.2.3.3 GR8, §2002:7.1.3.3 GR8), the
      *> comparison of REPLACE.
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
      *> 8, c) 4: the same for a national literal, N"P""Q" and N'P"Q'
      *> (unmatched: PQ is not equal to P"Q).
      *> 9, c) 4 a): the same for the delimiters of a boolean literal,
      *> B"10" and B'10' (unmatched: BT is not equal to 10).
      *> 10, c) 2: one operand of a concatenation expression matches
      *> alone (one text-word for the expression: DC).
      *> 11, c) 3: "each lowercase letter is equivalent to its
      *> corresponding uppercase letter" in a word (unmatched: none).
      *> 12, c) 3: "Except when used in the non-hexadecimal formats of
      *> alphanumeric and national literals": N"AB" is not N"ab"
      *> (folded: changed).
      *> 13, c) 3: the equivalence holds for a partial word too: px-
      *> matches the leftmost characters of PX-LX (unmatched: 0).
      *> 14, c) 3: a hexadecimal format is not excepted, so NX"004a"
      *> matches NX"004A" (unmatched: the content is the character of that
      *> code and not z).
      *> 15, b): a partial word matches the leftmost (LEADING) or the
      *> rightmost (TRAILING) characters alone; LX stands last in LA-LX
      *> and TX first in TX-TB, so neither is replaced (else: ac).
      *> 16, b): partial-word-1 may be as long as the text-word, "an
      *> equal number of contiguous characters": WW1 and WW2 name no
      *> data item and are replaced as a whole, by LEADING and by
      *> TRAILING.
      *> 17, e): the operand X1 Y1 fails at the second X1, and "the next
      *> successive source text-word is then considered as the leftmost
      *> source text-word", so the second X1 with Y1 matches (all the
      *> compared words stepped over: xxy).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLMATCH.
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
       01 PQ PIC X(2) VALUE "pq".
       01 BT PIC 1(2) VALUE B"01".
       01 OLD-V PIC X(4) VALUE "none".
       01 NAB PIC N(2) VALUE N"AB".
       01 PX-LX PIC X VALUE "0".
       01 NJ PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE
               ==X1 Y1== BY =="joined"==
               =="A" & "B"== BY =="ab"==
               =='Q"R'== BY =="qr"==
               LEADING ==LX== BY ==LA==
               TRAILING ==TX== BY ==TB==
               LEADING ==DEL-== BY ====
               ==K5 K6== BY =="five-six"==
               ==N'P"Q'== BY =="pq"==
               ==B'10'== BY ==B"01"==
               =="C"== BY =="c"==
               ==old-v== BY =="word"==
               ==N"ab"== BY ==N"zz"==
               LEADING ==px-== BY ==LA-==
               ==NX"004a"== BY ==N"z"==
               LEADING ==WW1== BY ==W6==
               TRAILING ==WW2== BY ==K5==.
           DISPLAY "1 " X1, Y1.
           DISPLAY "2 " "A"   &   "B".
           DISPLAY "3 " "Q""R".
           DISPLAY "4 " LX-LX.
           DISPLAY "5 " TX-TX.
           DISPLAY "6 " DEL-W6.
           DISPLAY "7 " K5
       >>DEFINE ZV AS 1
               K6.
           IF PQ = N"P""Q" DISPLAY "8 pq"
           ELSE DISPLAY "8 not matched".
           IF BT = B"10" DISPLAY "9 boolean"
           ELSE DISPLAY "9 not matched".
           DISPLAY "10 " "D" & "C".
           DISPLAY "11 " OLD-V.
           IF NAB = N"AB" DISPLAY "12 kept"
           ELSE DISPLAY "12 changed".
           DISPLAY "13 " PX-LX.
           MOVE NX"004A" TO NJ.
           IF NJ = N"z" DISPLAY "14 matched"
           ELSE DISPLAY "14 not matched".
           DISPLAY "15 " LA-LX TX-TB.
           DISPLAY "16 " WW1 WW2.
           DISPLAY "17 " X1 X1 Y1.
           STOP RUN.
