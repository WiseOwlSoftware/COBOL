      *>--- conformance-case
      *> id: pb7902_copy_replacing_selected_lines
      *> rules: [GR-7.2.1-p9,
      *>    GR-7.2.3.4-8, GR-7.2.3.4-9, GR-7.3.16.4-2,
      *>    GR-7.3.16.4-3, GR-7.3.16.4-1, 2014-GR-7.3.14.3-1,
      *>    SR-7.3.16.3-7, 2014-SR-7.3.14.2-7, 2014-GR-7.3.14.3-2,
      *>    2014-GR-7.3.14.3-3]
      *> accept: {from: 2002}
      *> files: [PB7902A.cpy, PB7902B.cpy, PB7902F.cpy, PB7902W.cpy]
      *> source-format: fixed
      *>---
      *> kb/Work PB7902 - COPY REPLACING compares the lines conditional
      *> compilation has selected, and no others.
      *> RULES (each run through scripts/spec/cite.py --check):
      *>   7.3.16.4 2) / 3) the lines of the path not taken "are omitted
      *>     from the resultant text"
      *>   7.2.1 step 1: "SOURCE FORMAT directives in the false path
      *>     shall be processed to correctly interpret input lines"
      *>   7.2.3.4 9) c) 5. "Each occurrence of a compiler directive
      *>     line is treated as a single space"
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   143       LEADING / TRAILING rewrite the selected entries
      *>             alone: PRE-A and C-SUF. The omitted PRE-B brings in
      *>             no NEW-B, so NEW-B is the program's own (4).
      *>   {both]    "[" "else1" "if2" are contiguous once "if1" is
      *>             omitted: one match across two IF directives.
      *>   [else1if2]  no operand can match: each needs a literal of a
      *>             path not taken. A comparison over the whole library
      *>             text prints a "bad" for each.
      *>   a-d       an IF whose condition is TRUE inside a false path
      *>             is omitted with it, so "a" "d" are contiguous.
      *>   p-q       the omitted block switches to free form and back;
      *>             "p" "q" are contiguous.
       >>DEFINE N AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7902SEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PB7902W REPLACING LEADING ==PRE== BY ==NEW==
                              TRAILING ==SUF== BY ==NEW==.
       01 NEW-B PIC X VALUE "4".
       01 R.
          05 R1 PIC X.
          05 R2 PIC X.
          05 R3 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE NEW-A TO R1.
           MOVE NEW-B TO R2.
           MOVE C-NEW TO R3.
           DISPLAY R.
           COPY PB7902A REPLACING =="[" "else1" "if2"==
               BY =="{both"==.
           COPY PB7902A REPLACING =="if1" "else1"== BY =="bad1"==
                                  =="if2" "else2"== BY =="bad2"==
                                  =="else2" "]"== BY =="bad3"==.
           COPY PB7902B REPLACING =="b" "c"== BY =="bad4"==
                                  =="c" "d"== BY =="bad5"==
                                  =="a" "d"== BY =="a-d"==.
           COPY PB7902F REPLACING =="p" "q"== BY =="p-q"==.
           STOP RUN.
