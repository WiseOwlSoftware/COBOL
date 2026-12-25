      *>--- conformance-case
      *> id: pb7902_copy_replacing_across_false_path
      *> rules: [GR-7.2.1-p9, GR-7.2.3.4-9, GR-7.3.16.4-3, GR-7.2.1-p6,
      *>    2014-GR-7.2-p7, 2014-GR-7.3.14.3-3]
      *> accept: {from: 2002}
      *> files: [PB7902M.cpy]
      *> source-format: fixed
      *>---
      *> kb/Work PB7902 - the lines of a false path take no part in the
      *> comparison or the replacement of COPY REPLACING.
      *> 7.2.1 step 1: "Lines that appear in the false path of an IF or
      *> EVALUATE directive ... may be omitted from the expanded
      *> compilation group", which is before step 2 replaces, and the
      *> steps may be carried out "in any manner as long as the final
      *> result is the same"; 7.3.16.4 GR3: when the condition is FALSE
      *> "all lines of text-1 are omitted from the resultant text".
      *> The library text is MOVE "M" TO X, an omitted DISPLAY "dead",
      *> then DISPLAY X.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   ACROSS  the matched words stand on both sides of the omitted
      *>           block; 7.2.3.4 GR9 c) 5 makes each directive line a
      *>           single space. Comparing "dead" prints M.
      *>   M       half of pseudo-text-1 stands in the omitted block, so
      *>           nothing matches. Comparing it prints LEAK.
      *>   M       the match would start in the omitted block and take
      *>           the live DISPLAY X with it, printing nothing.
       >>DEFINE N AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7902ACR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "init".
       PROCEDURE DIVISION.
           COPY PB7902M REPLACING ==TO X DISPLAY X==
               BY ==TO X DISPLAY "ACROSS"==.
           COPY PB7902M REPLACING ==X DISPLAY "dead"==
               BY ==X DISPLAY "LEAK"==.
           COPY PB7902M REPLACING =="dead" DISPLAY X==
               BY ==DISPLAY "TAIL"==.
           STOP RUN.
