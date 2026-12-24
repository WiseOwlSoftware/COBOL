      *>--- conformance-case
      *> id: suite14_source_format_default_fixed
      *> rules: [GR-7.3.24.3-2, 2014-GR-7.3.19.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:7.3.19.2 GR2: "The default reference format of a
      *> compilation group is fixed form."
      *> No SOURCE FORMAT directive stands before the free-form part,
      *> so the lines up to it are read in fixed form: columns 1 to 6
      *> may hold "any character in the computer's coded character
      *> set" (§2014:6.3.1 p1), and an asterisk in column 7 makes a
      *> comment line. Read in free form the words in columns 1 to 6
      *> would be text of the program and the asterisk no comment.
      *> After the directive a statement starts in column 1.
IDENTI IDENTIFICATION DIVISION.
PROGRA PROGRAM-ID. S14SFDEF.
DATA   DATA DIVISION.
WORKIN WORKING-STORAGE SECTION.
000001 01 A PIC X(5) VALUE "FIXED".
STOP   PROCEDURE DIVISION.
       MAIN-P.
ZZZZZZ*    DISPLAY "A COMMENT LINE"
MOVE A     DISPLAY A
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE"
STOP RUN.
