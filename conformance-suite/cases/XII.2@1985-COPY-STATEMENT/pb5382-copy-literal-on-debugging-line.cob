      *>--- conformance-case
      *> id: pb5382-copy-literal-on-debugging-line
      *> rules: [1985-GR-XII.2.4-9]
      *> files: [PB5382LL.cpy]
      *> flag: {kind: syntax, at: [85], why: "the text of the COPY
      *>    statement and the library text decide it"}
      *> control: pb5382-copy-literal-on-debugging-line-control
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR9: "If replacement requires that the continued
      *> literal be continued on a debugging line, the program is in
      *> error." XLIT stands on a debugging line of the library text
      *> PB5382LL. The literal of pseudo-text-2 has 78 characters, more
      *> than area B of one line holds, so it is continued; the literal
      *> of the control has two and is not. The marked line is the
      *> debugging line of the library text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5382K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           COPY PB5382LL REPLACING ==XLIT== BY
           =="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "BBBBBBBBBBBBBBBBBBBB"==.
           STOP RUN.
