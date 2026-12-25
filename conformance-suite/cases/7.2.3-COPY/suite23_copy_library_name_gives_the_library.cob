      *>--- conformance-case
      *> id: suite23_copy_library_name_gives_the_library
      *> rules: [GR-7.2.3.4-2, GR-7.2.3.4-3, FMT-7.2.3.2,
      *>    2014-GR-7.2.2.3-2, 2002-GR-7.1.2.3-2, 2002-GR-7.1.2.3-3,
      *>    2014-GR-7.2.2.3-3, GR-7.2.3.4-12, 2014-GR-7.2.2.3-13,
      *>    2002-GR-7.1.2.3-14]
      *> accept: {from: 2002}
      *> files: [S23TXT.cpy]
      *> libraries: {LIBA: [S23TXT.cpy], LIBB: [S23TXT.cpy]}
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.4 GR2: "Library-name-1 names a resource that shall
      *> be available to the compiler and shall provide access to the
      *> library text referenced by text name-1." GR3: "When neither
      *> library-name-1 nor literal-2 is specified, a default COBOL
      *> library is used."
      *> Three libraries hold a text of the same name, each with a line
      *> of its own: LIBA, LIBB and the default library. OF and IN name
      *> the library, and the COPY statement without either takes the
      *> text of the default library.
      *> Fails if a library-name is ignored (one text is copied each
      *> time), or if a statement without one keeps the library named
      *> last.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23LIB.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY S23TXT OF LIBA.
           COPY S23TXT IN LIBB.
           COPY S23TXT.
           COPY S23TXT OF LIBA.
           STOP RUN.
