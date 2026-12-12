      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2_source_format_default_fixed
      *> rules: [2002-GR-7.2.18.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.18.2 GR2 - "The default reference format of a
      *>   compilation group is fixed form." No SOURCE FORMAT directive
      *>   appears, so every line is read in 2002 fixed form (6.2):
      *>   the sequence number area holds any character (§2002:6.2.1)
      *>   and the indicator area holds the 2002 fixed indicators of
      *>   §2002:6.1.1 - '*' and '/' comment lines and the 'D' and 'd'
      *>   debugging indicators. A debugging line "has the
      *>   characteristics of a comment line if the WITH DEBUGGING MODE
      *>   clause is not specified" (§2002:6.2.7), so it is compiled
      *>   in G2SFD1 and is a comment in G2SFD1N. (Debugging lines are
      *>   obsolete at 2002, 6.1.2 NOTE: an obsolete warning only.)
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   DEBUG-UPPER / DEBUG-LOWER - D and d in column 7 under
      *>     DEBUGGING MODE are debugging lines and compile; read as
      *>     free form the D would be a word and the lines would fail.
      *>   SEQ-AREA-OK - "A1B2C3" and the other labels in columns 1-6
      *>     are sequence numbers; the * and / lines are comments, so
      *>     COMMENT-STAR and COMMENT-SLANT never print.
      *>   N-MAIN - G2SFD1N has no DEBUGGING MODE: its D and d lines
      *>     are comments, so N-DEBUG-UPPER/LOWER never print.
ABCDEF IDENTIFICATION DIVISION.
ABCDEF PROGRAM-ID. G2SFD1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-KIND WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
XYZ001*    DISPLAY "COMMENT-STAR"
XYZ002/    DISPLAY "COMMENT-SLANT"
SEQ003D    DISPLAY "DEBUG-UPPER"
SEQ004d    DISPLAY "DEBUG-LOWER"
A1B2C3     DISPLAY "SEQ-AREA-OK"
           CALL "G2SFD1N"
           GOBACK.
       END PROGRAM G2SFD1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SFD1N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-KIND.
       PROCEDURE DIVISION.
       MAIN-PARA.
      D    DISPLAY "N-DEBUG-UPPER"
      d    DISPLAY "N-DEBUG-LOWER"
           DISPLAY "N-MAIN"
           GOBACK.
       END PROGRAM G2SFD1N.
      *>--- test
      *> id: g2_source_format_library_text
      *> rules: [2002-GR-7.2.18.2-3, 2002-GR-7.2.18.2-5]
      *> accept: [2002]
      *> files: [g2sfl2a.cpy, g2sfl2b.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.2.18.2 GR3 - "The default reference format of library
      *>   text is the reference format that was in effect for the COPY
      *>   statement that resulted in processing of this library text."
      *> §2002:7.2.18.2 GR5 - a SOURCE FORMAT directive in library text
      *>   is in effect "until another SOURCE FORMAT directive is
      *>   encountered or the end of the library text is reached", and
      *>   afterwards "the reference format shall revert to the
      *>   reference format that was in effect for the COPY statement".
      *> Each leg is a 2002 debugging line, whose form differs by
      *>   format: 'D'/'d' in the fixed indicator area (§2002:6.1.1) or
      *>   the floating >>D, "a debugging line when followed by at least
      *>   one space character" (§2002:6.1.2), written in column 1 so a
      *>   fixed-form reading would see the indicator area hold 'S'.
      *>   WITH DEBUGGING MODE compiles them (§2002:6.2.7, 6.3.4).
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [LIB-D-FIXED]  GR3: g2sfl2a is copied from fixed text, so it
      *>                  starts fixed; read free, 'D' is a word.
      *>   [LIB-D-FREE] [LIB-FREE]  GR5: its own >>SOURCE FORMAT FREE
      *>                  holds to its end; read fixed, column 1-6 text
      *>                  is a sequence number and the lines fail.
      *>   [MAIN-D-FIXED] [MAIN-FIXED]  GR5: after g2sfl2a the main
      *>                  text reverts to fixed: a 'D' line and 000400
      *>                  in the sequence area.
      *>   [LIB2-D-FREE]  GR3: g2sfl2b is copied from free text, so its
      *>                  first line, >>D in column 1, is free form.
      *>   [LIB2-D-FIXED] GR5: its >>SOURCE FORMAT FIXED, then a 'd'
      *>                  line in column 7.
      *>   [MAIN-D-FREE] [MAIN-FREE]  GR5: after g2sfl2b the main text
      *>                  reverts to free form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SFL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-KIND WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY g2sfl2a.
      D    DISPLAY "[MAIN-D-FIXED]"
000400     DISPLAY "[MAIN-FIXED]"
       >>SOURCE FORMAT FREE
COPY g2sfl2b.
>>D DISPLAY "[MAIN-D-FREE]"
DISPLAY "[MAIN-FREE]"
GOBACK.
       END PROGRAM G2SFL2.
