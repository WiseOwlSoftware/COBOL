      *>--- conformance-case
      *> id: copy_from_a_library_with_replacing
      *> rules: [FMT-7.2.3.2, 2014-FMT-7.2.2.1, 2002-FMT-7.1.2.1]
      *> accept: {from: 2002}
      *> files: [P7B3TXT.cpy]
      *> libraries: {LIBA: [P7B3TXT.cpy], LIBB: [P7B3TXT.cpy]}
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.1 (§2014:7.2.2.1, §2023:7.2.3.2): the REPLACING
      *> phrase follows the phrase that names the library, OF or IN.
      *> Three libraries hold a text P7B3TXT, a DISPLAY of a literal of
      *> its own and of the word TAG. The program has no data item TAG.
      *> Fails if the REPLACING phrase is refused or dropped behind the
      *> library-name (TAG is undefined then), or if the library-name is
      *> dropped before it (DEFAULT is displayed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7B3CPY.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY P7B3TXT OF LIBA REPLACING ==TAG== BY =="ONE"==.
           COPY P7B3TXT IN LIBB REPLACING ==TAG== BY =="TWO"==.
           STOP RUN.
