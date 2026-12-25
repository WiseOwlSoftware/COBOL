      *>--- conformance-case
      *> id: pseudo_text_2_of_no_one_and_several_words
      *> rules: [2002-SR-7.1.2.2-7, 2002-SR-7.1.3.2-4,
      *>    2014-SR-7.2.2.2-7, 2014-SR-7.2.3.2-4, SR-7.2.3.3-7,
      *>    SR-7.2.4.3-4]
      *> accept: {from: 2002}
      *> files: [PT2TEXT.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR7 (COPY) and §2023:7.2.4.3 SR4 (REPLACE):
      *> "Pseudo-text-2 shall contain zero, one, or more text-words."
      *> Each statement has the three forms. The word XX is replaced
      *> by nothing, YY by one text-word, a literal, and ZZ by three,
      *> a whole DISPLAY statement. REPLACE does the same with the
      *> words P1, P2 and P3.
      *> Fails if one of the forms is refused, or if a word of
      *> pseudo-text-2 is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PT2WORDS.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PT2TEXT REPLACING ==XX== BY ====
                                  ==YY== BY =="ONE"==
                                  ==ZZ== BY ==DISPLAY "TH" "REE"==.
           REPLACE ==P1== BY ====
                   ==P2== BY =="ONE"==
                   ==P3== BY ==DISPLAY "TH" "REE"==.
           DISPLAY "C" P1 "D".
           DISPLAY P2.
           P3.
           STOP RUN.
