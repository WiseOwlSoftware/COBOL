      *>--- conformance-case
      *> id: replace-incorrect-after-copy-replacing
      *> rules: [2002-SR-7.1-p3, 2014-SR-7.2-p3, SR-7.2.1-p3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: replace-incorrect-after-copy-replacing-control
      *> files: [RPLWORD.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1: "REPLACE statements shall be syntactically correct
      *> after the action of the replacing phrase of the COPY
      *> statement." The library text holds a REPLACE statement whose
      *> word BY is written LINK:
      *>     REPLACE =="OLD"== LINK =="NEW"==.
      *> The COPY statement of the program makes TO of it, so what is
      *> left is no REPLACE statement of the general format
      *> (§2002:7.1.3.1). The control makes BY of it.
      *> Fails if the text is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLCPY.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY RPLWORD REPLACING ==LINK== BY ==TO==.
           DISPLAY "OLD".
           STOP RUN.
