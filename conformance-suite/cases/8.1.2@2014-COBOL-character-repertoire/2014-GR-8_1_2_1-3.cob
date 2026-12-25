      *>--- conformance-case
      *> id: 2014-GR-8_1_2_1-3
      *> rules: [2014-GR-8.1.2.1-3, GR-8.1.3.2-3, 2002-GR-8.1.2.1-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.1.2.1 GR3 a) and §2023:8.1.3.2 GR3 a): "COBOL basic
      *> letters, when specified in the non-hexadecimal formats of
      *> alphanumeric and national literals, are treated in a
      *> case-sensitive manner, unless specific rules require
      *> otherwise. COBOL basic letters appearing elsewhere within the
      *> compilation group are treated in a case-insensitive manner."
      *> Case-sensitive: "aBc" is not "ABC", N"aB" is not N"AB".
      *> Case-insensitive, all written in small letters: the reserved
      *> words, the function-name, a user-defined word written in both
      *> ways, the prefixes n and x, the hexadecimal digits a and b,
      *> and the picture symbols x, n, z and cr.
      *> Fails if the compiler knows any of them in capitals only, or
      *> reads x"4a4b" as other characters than X"4A4B".
       identification division.
       program-id. lc14low.
       data division.
       working-storage section.
       01 Item-A pic x(3) value "aBc".
       01 N-A pic n(2) usage national value n"aB".
       01 h pic x(2) value x"4a4b".
       01 e pic zz9.9.
       01 t pic z,zz9cr.
       procedure division.
       main-para.
           if item-a = "ABC" display "SAME" else display "DIFF".
           if ITEM-a = "aBc" display "SAME" else display "DIFF".
           if n-a = N"AB" display "SAME" else display "DIFF".
           if N-A = n"aB" display "SAME" else display "DIFF".
           if h = X"4A4B" display "SAME" else display "DIFF".
           move 12.5 to E.
           display e.
           move -7 to T.
           display t.
           if function upper-case(Item-a) = "ABC"
               display "SAME" else display "DIFF".
           stop run.
