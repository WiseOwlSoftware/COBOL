      *>--- conformance-case
      *> id: copy_replacing_matching_items
      *> rules: [GR-7.2.3.4-9, 2014-GR-7.2.2.3-10, 2002-GR-7.1.2.3-10,
      *>    FMT-7.2.3.2, 2014-FMT-7.2.2.1, 2002-FMT-7.1.2.1]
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
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYMATCH REPLACING
               ==X1 Y1== BY =="joined"==
               =="A" & "B"== BY =="ab"==
               =='Q"R'== BY =="qr"==
               LEADING ==LX== BY ==LA==
               TRAILING ==TX== BY ==TB==
               LEADING ==DEL-== BY ====
               ==K5 K6== BY =="five-six"==
               ==S1 T1== BY =="semicolon"==
               ==N'P"Q'== BY =="pq"==.
           STOP RUN.
