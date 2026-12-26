      *>--- conformance-case
      *> id: continued_library_text_before_replacing
      *> rules: [GR-6.5-p1, 2002-GR-6.4-p1]
      *> accept: {from: 2002}
      *> files: [CLTBR.cpy]
      *> source-format: fixed
      *>---
      *> §2023:6.5 p1 (§2002:6.4 p1): "Source text and library text in
      *> fixed-form reference format are logically converted to free-form
      *> reference format before the application of replacing and
      *> conditional compilation actions. Continued and continuation
      *> lines in fixed format and in free format are concatenated to
      *> remove continuation indicators".
      *> CLTBR has one DISPLAY statement whose literal "HELLOWORLD" is
      *> continued with the fixed continuation indicator after its fifth
      *> character. The first COPY replaces the literal by the REPLACING
      *> phrase, the second is the text as it stands, the third is
      *> replaced by a REPLACE statement.
      *> Fails if the replacing looks at the lines of the library text
      *> before they are joined: HELLOWORLD three times.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLTBRM.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CLTBR REPLACING =="HELLOWORLD"== BY =="BY COPY"==.
           COPY CLTBR.
           REPLACE =="HELLOWORLD"== BY =="BY REPLACE"==.
           COPY CLTBR.
           REPLACE OFF.
           STOP RUN.
