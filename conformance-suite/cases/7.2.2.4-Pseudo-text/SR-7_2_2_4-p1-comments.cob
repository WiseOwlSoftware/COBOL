      *>--- conformance-case
      *> id: SR-7_2_2_4-p1-comments
      *> rules: [SR-7.2.2.4-p1, 2014-SR-7.2.1.3-p1, 2002-SR-7.1.1.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.2.4: pseudo-text may be zero or more text-words,
      *> comments and the separator space. A comment line stands in
      *> pseudo-text-1, an inline comment in pseudo-text-2, and NOISE
      *> is replaced by no text-word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMM.
       PROCEDURE DIVISION.
           REPLACE ==SHOW
      * a comment line inside pseudo-text-1
                     IT== BY ==DISPLAY *> inline, inside pseudo-text-2
                     "SEEN"==
                   ==NOISE== BY ====.
           SHOW IT NOISE
           SHOW
      * a comment between the text-words
             IT.
           STOP RUN.
