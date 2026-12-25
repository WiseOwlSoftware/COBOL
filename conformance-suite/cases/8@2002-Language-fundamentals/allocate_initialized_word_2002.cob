      *>--- conformance-case
      *> id: allocate_initialized_word_2002
      *> rules: [2002-SR-8.10-T1.23, 2014-SR-8.10-T1.31]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.10: INITIALIZED is a context-sensitive word of the
      *> ALLOCATE statement. In that statement it is the keyword,
      *> elsewhere here a data-name. §2002:14.8.3.3 GR7: with
      *> INITIALIZED "the allocated storage is initialized as if an
      *> INITIALIZE data-name-1 WITH FILLER ALL TO VALUE THEN TO DEFAULT
      *> statement were executed", so B holds its VALUE, BASE. The item
      *> named INITIALIZED keeps HELLO.
      *> A compiler that takes the word as a name in the ALLOCATE
      *> statement refuses the program or leaves B without its VALUE;
      *> one that reserves the word refuses the data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCINI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INITIALIZED PIC X(5) VALUE "HELLO".
       01 B PIC X(4) VALUE "BASE" BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE B INITIALIZED
           DISPLAY "[" B "] " INITIALIZED
           STOP RUN.
