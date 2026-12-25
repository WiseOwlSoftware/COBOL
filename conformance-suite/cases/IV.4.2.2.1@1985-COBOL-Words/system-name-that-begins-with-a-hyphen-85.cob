      *>--- conformance-case
      *> id: system-name-that-begins-with-a-hyphen-85
      *> rules: [1985-SR-IV.4.2.2.1.2-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-sysname-trailing-hyphen-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.2 p1: a system-name has the characters A to Z,
      *> 0 to 9 and the hyphen, "except that the '-' may not appear as
      *> the first or last character". The computer-name of the marked
      *> line begins with one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNMFH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     SOURCE-COMPUTER. -ABC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
