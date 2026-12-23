      *>--- conformance-case
      *> id: pb8238_literals_of_copy_and_replace_statements
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> files: [PB8238N.cpy]
      *> portable: unverified
      *>---
      *> The control of
      *> pb8238-unselected-copy-replacing-literal and
      *> pb8238-unmatched-replace-literal: literals of the
      *> formats of 2002 in a COPY and a REPLACE statement are
      *> accepted (§2002:7.1; §2014:7.2; §2023:7.2.1), in the
      *> false path of an IF directive and where nothing
      *> matches them. The library text's DISPLAY statement and
      *> the program's own two are what it does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8238L.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
           COPY PB8238N REPLACING =="Q"== BY ==B"1"==.
           COPY PB8238N REPLACING ==X"41"== BY ==N"A"==.
       >>END-IF
           COPY PB8238N REPLACING ==B"0"== BY ==B"1"==.
           REPLACE ==BX"1F"== BY ==NX"0041"==.
           DISPLAY "A".
           REPLACE OFF.
           DISPLAY "OK".
           STOP RUN.
