      *>--- conformance-case
      *> id: suite23_listing_leaves_the_program_whole
      *> rules: [FMT-7.3.18.2, GR-7.3.18.3-1, GR-7.3.18.3-4,
      *>    GR-7.3.18.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.18.2: LISTING { ON | OFF }, ON an optional word, so
      *> LISTING alone implies ON.
      *> §2023:7.3.18.3 GR1: "Whether the compiler produces a source
      *> listing is implementor-defined. If the compiler does not
      *> produce a source listing, the LISTING directive shall be
      *> ignored." GR4: "If OFF is specified, source lines shall not be
      *> listed until a LISTING directive specifying or implying the ON
      *> phrase is encountered"; GR5: "If ON is specified or implied,
      *> source lines shall be listed". The directives act on the
      *> listing alone, so with a listing or without one the lines
      *> after OFF are part of the program: an item, a statement and an
      *> operand of one.
      *> Fails if a form of the directive is refused, or if the lines
      *> that are not listed are left out of the program.
       >>LISTING
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23LIST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>LISTING OFF
       01 W-A PIC X(5) VALUE "ALPHA".
       >>LISTING ON
       01 W-B PIC X(4) VALUE "BETA".
       PROCEDURE DIVISION.
       MAIN-P.
       >>LISTING OFF
           DISPLAY W-A
       >>LISTING OFF
           DISPLAY W-B
       >>LISTING
           DISPLAY "GAMMA"
       >>LISTING OFF
               " DELTA"
       >>LISTING ON
           STOP RUN.
