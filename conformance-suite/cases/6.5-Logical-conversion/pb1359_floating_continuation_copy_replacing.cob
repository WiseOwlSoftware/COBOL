      *>--- conformance-case
      *> id: pb1359_floating_continuation_copy_replacing
      *> rules: [GR-6.5-8, SR-7.2.3.3-8, GR-6.5-p1, 2014-GR-6.5-p1,
      *>    2014-GR-7.2-p6, 2014-GR-6.5-8, 2014-SR-7.2.2.2-8,
      *>    2014-GR-6.5-p3, 2002-SR-7.1.2.2-8, 2002-GR-6.4-9,
      *>    2002-GR-6.4-p3, GR-6.5-p3]
      *> accept: {from: 2002}
      *> files: [PB1359BK.cpy]
      *> source-format: fixed
      *>---
      *> kb/Work PB1359 - a literal continued with the FLOATING indicator
      *> inside COPY REPLACING pseudo-text. 7.2.3.3 SR8 lets pseudo-text be
      *> continued by the rules of reference format; 6.5 4) and 8) join the
      *> three lines BEFORE text manipulation, so pseudo-text-1 is the
      *> literal "HELLO", which matches the library text's "HELLO" and
      *> pseudo-text-2 is "WORLD".
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1359CP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500     COPY PB1359BK REPLACING =="HEL"-
000600         "LO"== BY =="WOR"-
000700         "LD"==.
000800 PROCEDURE DIVISION.
000900     DISPLAY AA-X.
001000     STOP RUN.
