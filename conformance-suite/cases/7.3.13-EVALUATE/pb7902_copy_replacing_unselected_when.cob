      *>--- conformance-case
      *> id: pb7902_copy_replacing_unselected_when
      *> rules: [GR-7.2.3.4-9, GR-7.3.13.4-4, GR-7.3.13.4-5,
      *>    GR-7.3.13.4-8, GR-7.3.13.4-10, GR-7.2.1-p9, GR-7.3.13.4-1,
      *>    2014-GR-7.3.10.3-1, 2002-GR-7.2.10.3-1, 2002-GR-7.2.10.3-4,
      *>    2014-GR-7.3.10.3-4]
      *> accept: {from: 2002}
      *> files: [PB7902E.cpy, PB7902T.cpy]
      *> source-format: fixed
      *>---
      *> kb/Work PB7902 - the text of a WHEN phrase the EVALUATE
      *> directive does not select takes no part in COPY REPLACING.
      *> 7.3.13.4 4) (and 5), 8), 10)): "All lines of text-1 associated
      *> with other WHEN phrases in that EVALUATE directive and all
      *> lines of text-2 associated with a WHEN OTHER phrase are omitted
      *> from the resultant text".
      *> EXPECTED OUTPUT, DERIVED: whichever phrase is selected, its
      *> literal and "end" are contiguous library text-words, each
      *> directive line between them being a single space (7.2.3.4 9) c)
      *> 5.), so the J operand of that phrase matches; the BAD operands
      *> name literals of two phrases, which are never both there.
      *>   J1 J2 J3  format 1, V = 1, 2, 3. Comparing the unselected
      *>             text matches a BAD operand first (V = 1 printed
      *>             BAD1; V = 2 took "w2" with the unselected "w1").
      *>   K1 K2     format 2, V = 1, 2.
      *>   end       format 2, V = 3: no phrase is selected.
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7902WHEN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB7902E REPLACING =="w1" "w2"== BY =="BAD1"==
               =="w2" "wo"== BY =="BAD2"== =="w1" "end"== BY =="J1"==
               =="w2" "end"== BY =="J2"== =="wo" "end"== BY =="J3"==.
           COPY PB7902T REPLACING =="t1" "t2"== BY =="BAD3"==
               =="t1" "end"== BY =="K1"== =="t2" "end"== BY =="K2"==.
       >>DEFINE V AS 2 OVERRIDE
           COPY PB7902E REPLACING =="w1" "w2"== BY =="BAD1"==
               =="w2" "wo"== BY =="BAD2"== =="w1" "end"== BY =="J1"==
               =="w2" "end"== BY =="J2"== =="wo" "end"== BY =="J3"==.
           COPY PB7902T REPLACING =="t1" "t2"== BY =="BAD3"==
               =="t1" "end"== BY =="K1"== =="t2" "end"== BY =="K2"==.
       >>DEFINE V AS 3 OVERRIDE
           COPY PB7902E REPLACING =="w1" "w2"== BY =="BAD1"==
               =="w2" "wo"== BY =="BAD2"== =="w1" "end"== BY =="J1"==
               =="w2" "end"== BY =="J2"== =="wo" "end"== BY =="J3"==.
           COPY PB7902T REPLACING =="t1" "t2"== BY =="BAD3"==
               =="t1" "end"== BY =="K1"== =="t2" "end"== BY =="K2"==.
           STOP RUN.
