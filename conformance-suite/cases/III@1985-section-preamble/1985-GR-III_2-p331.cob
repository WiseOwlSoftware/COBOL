      *>--- conformance-case
      *> id: 1985-GR-III_2-p331
      *> rules: [1985-GR-III.2-p331, 1985-SR-IV.4.2.2.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:III.2 NOTE 2 (after the COBOL character set table):
      *> "When the computer character set includes lowercase letters,
      *> they may be used in character-strings and text words. Except
      *> when used in nonnumeric literals and some PICTURE symbols,
      *> each lowercase letter is equivalent to the corresponding
      *> uppercase letter." The program writes its words and a data-name
      *> in lowercase and refers to the data-name in uppercase (the same
      *> name), and writes a lowercase PICTURE symbol x; the letters of
      *> a nonnumeric literal stay distinct, so "abc" is not equal to
      *> "ABC" (kb/Work PB6745, refuter 85z-01).
       identification division.
       program-id. lowernote.
       data division.
       working-storage section.
       01  word-one   pic x(3) value "abc".
       01  word-two   pic x(3) value "ABC".
       01  Mixed-Name pic x    value "7".
       procedure division.
       main-para.
           if WORD-ONE = word-two
               display "LITERAL LETTERS EQUAL"
           else
               display "LITERAL LETTERS DISTINCT"
           end-if.
           display "NAME " MIXED-NAME " " mixed-name.
           move "q" to word-one.
           display "WORD " WORD-ONE.
           stop run.
