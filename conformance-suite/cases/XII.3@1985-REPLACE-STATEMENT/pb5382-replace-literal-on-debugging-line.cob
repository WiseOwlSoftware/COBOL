      *>--- conformance-case
      *> id: pb5382-replace-literal-on-debugging-line
      *> rules: [1985-GR-XII.3.4-11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the text of the REPLACE
      *>    statement and the text it replaces decide it"}
      *> control: pb5382-replace-literal-on-debugging-line-control
      *>---
      *> §1985:XII.3.4 GR11: "If replacement requires the continued
      *> literal to be continued on a debugging line, the program is in
      *> error."
      *> XLIT stands on a debugging line. The literal of pseudo-text-2
      *> has 78 characters, more than area B of one line holds, so it is
      *> continued; the literal of the control has two and is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5382L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
           REPLACE ==XLIT== BY
           =="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "BBBBBBBBBBBBBBBBBBBB"==.
       MAIN-PARA.
           DISPLAY "START".
<<    D    DISPLAY XLIT.
           STOP RUN.
