      *>--- conformance-case
      *> id: pb988-end-program-missing-container
      *> rules: [SR-10.7.3-1, 2014-SR-10.7.2-1, 2002-SR-10.6.2-1,
      *>    1985-GR-X.2.5.4-1, 1985-SR-X.2.3.2-1]
      *> flag: {kind: syntax, at: {from: 85}, why: "the rule is a
      *>    requirement on the source text: the header is absent from
      *>    it"}
      *> control: pb988-end-program-missing-container-control
      *> source-format: fixed
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR1:
      *>   "An end marker shall be present in every source unit that
      *>   contains, is contained in, or precedes another source unit."
      *>   cite.py: OK  10.7.3 1)
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. PB988C.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB988CN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988CN.
       PROCEDURE DIVISION.
       NMAIN.
           DISPLAY "NESTED".
       END PROGRAM PB988CN.
