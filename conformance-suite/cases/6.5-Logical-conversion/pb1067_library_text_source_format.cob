      *>--- conformance-case
      *> id: pb1067_library_text_source_format
      *> rules: [GR-6.5-7, GR-6.5-9, GR-7.3.4-5, GR-7.3.24.3-1,
      *>    GR-7.3.24.3-3, GR-7.3.24.3-5, GR-6.1-p1, GR-6.5-p1,
      *>    GR-7.2.1-p6, GR-7.2.1-p8, 2014-GR-6.1-p1, 2014-GR-6.5-7,
      *>    2014-GR-7.3.3-4, 2014-GR-7.3.19.2-1, 2014-GR-7.3.19.2-3,
      *>    2014-GR-7.3.19.2-5, 2014-SR-6.3.1-p1, 2014-SR-6.2.2-p1,
      *>    2014-GR-6.5-p2, 2014-GR-7.2.1.2-p1, GR-6.5-p2,
      *>    2002-GR-7.2.3-4, GR-6.1-1, 2002-GR-6-1, 2014-GR-6.1-1,
      *>    2002-SR-6.2.1-p1, SR-6.3.2-p1, 2002-SR-6.3-p1,
      *>    2014-SR-6.4-p1, SR-6.4.1-p1, 2002-GR-7.2.18.2-1,
      *>    2002-GR-6.4-1, 2002-GR-6-p1, GR-6.5-1, 2002-GR-6.4-8,
      *>    2002-GR-6.4-10, 2014-GR-6.5-9, 2002-GR-7.2.18.2-3,
      *>    2002-GR-7.2.18.2-5, 2002-SR-6.1.2-p1, SR-6.2.3.1-p1,
      *>    2002-GR-6.4-p2, 2002-GR-7.1.1.2-p1, GR-7.2.2.3-p1,
      *>    SR-7.3.3-3, 2014-SR-7.3.2-3, 2002-SR-7.2.2-3]
      *> accept: {from: 2002}
      *> files: [pb1067a.cpy, pb1067b.cpy]
      *> source-format: fixed
      *>---
      *> kb/Work PB1067 - library text is logically converted by the
      *> same 6.5 walker as the source text, starting in the format in
      *> effect for its COPY statement; its own SOURCE FORMAT
      *> directives switch it, and the COPY's text reverts after it.
      *> RULES (each run through scripts/spec/cite.py --check):
      *>   7.3.24.3 1) "shall be treated as fixed form if FIXED is
      *>     specified, or as free form if FREE is specified" -> OK 1)
      *>   7.3.24.3 3) "The default reference format of library text
      *>     is the reference format that was in effect for the COPY
      *>     statement"                                     -> OK 3)
      *>   7.3.24.3 5) "the reference format shall revert to the
      *>     reference format that was in effect for the COPY
      *>     statement"                                     -> OK 5)
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [CPY-FIXED]  pb1067a starts fixed (the COPY is in fixed
      *>                form): its sequence area is not program text.
      *>   [CPY-FREE]   pb1067a's >>SOURCE FREE makes its next line
      *>                free form; read as fixed it was dropped.
      *>   [MAIN-FIXED] after pb1067a the main text is fixed form
      *>                again: 000400 is its sequence area.
      *>   [LIB-FREE]   pb1067b, copied from free-form text, starts
      *>                free: its DISPLAY in column 1 is program text.
      *>   [LIB-FIXED]  pb1067b switches itself to fixed form.
      *>   [MAIN-FREE]  after pb1067b the main text is free form
      *>                again, so a DISPLAY in column 1 is program text.
       >>SOURCE FORMAT FIXED
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1067SRC02.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY pb1067a.
000400     DISPLAY "[MAIN-FIXED]"
       >>SOURCE FORMAT FREE
COPY pb1067b.
DISPLAY "[MAIN-FREE]"
STOP RUN.
