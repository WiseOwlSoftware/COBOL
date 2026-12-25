      *>--- conformance-case
      *> id: pb7902_copy_replacing_selected_lines_2002
      *> rules: [2002-GR-7.1-p5, 2002-GR-7.1.2.3-8, 2002-GR-7.1.2.3-10,
      *>    2002-GR-7.2.3-1, 2002-GR-7.2.13.3-2, 2002-GR-7.2.13.3-3,
      *>    2002-GR-7.2.10.3-4, 2002-GR-7.2.10.3-5, 2002-GR-7.1-2,
      *>    2002-GR-7.2.4-p1]
      *> accept: [2002]
      *> files: [PB7902G.cpy, PB7902H.cpy, PB7902I.cpy]
      *> source-format: fixed
      *>---
      *> kb/Work PB7902 - at COBOL-2002 the lines of a false path take
      *> no part in COPY REPLACING, whatever the form of the operand.
      *> 7.1 1) "Lines that appear in the false path of an IF or
      *> EVALUATE directive ... may be omitted from the expanded
      *> compilation group", before 2) replaces, and the processing may
      *> be any "as long as the final result is the same"; 7.2.13.3 3)
      *> and 7.2.10.3 4), 5) omit the lines of the paths not taken.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   AA[L3]T1    N = 2: "lit" is selected and literal-3 names it;
      *>               WS-B is not there for word-1 to replace.
      *>   AAW2T1      N = 1: word-1 WS-B is replaced by word-2, and
      *>               "lit" is not there for literal-3.
      *>   J2 / J1 / J3  the selected WHEN phrase's literal and "end"
      *>               are contiguous; no two phrases' literals are.
      *>   k-k2        a match across the DEFINE line, a single space;
      *>   n1-end      the DEFINE took effect in the order encountered.
       >>DEFINE N AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7902OLD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC XX VALUE "AA".
       01 WS-B PIC XX VALUE "BB".
       01 WS-C PIC XX VALUE "W2".
       01 TB VALUE "T1T2".
          05 TAB PIC XX OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB7902G REPLACING "lit" BY "[L3]" WS-B BY WS-C.
           COPY PB7902H REPLACING =="w1" "w2"== BY =="BAD1"==
               =="w2" "wo"== BY =="BAD2"== =="w1" "end"== BY =="J1"==
               =="w2" "end"== BY =="J2"== =="wo" "end"== BY =="J3"==.
       >>DEFINE N AS 1 OVERRIDE
           COPY PB7902G REPLACING "lit" BY "[L3]" WS-B BY WS-C.
           COPY PB7902H REPLACING =="w1" "w2"== BY =="BAD1"==
               =="w2" "wo"== BY =="BAD2"== =="w1" "end"== BY =="J1"==
               =="w2" "end"== BY =="J2"== =="wo" "end"== BY =="J3"==.
       >>DEFINE N AS 3 OVERRIDE
           COPY PB7902H REPLACING =="w1" "w2"== BY =="BAD1"==
               =="w2" "wo"== BY =="BAD2"== =="w1" "end"== BY =="J1"==
               =="w2" "end"== BY =="J2"== =="wo" "end"== BY =="J3"==.
           COPY PB7902I REPLACING =="k" "k2"== BY =="k-k2"==
               =="n1" "n2"== BY =="BAD3"== =="n2" "end"== BY =="BAD4"==
               =="n1" "end"== BY =="n1-end"==.
           STOP RUN.
