      *>--- conformance-case
      *> id: suite23_copy_suppress_copies_the_text
      *> rules: [FMT-7.2.3.2]
      *> accept: {from: 2023}
      *> files: [S23SUPA.cpy, S23SUPB.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.2: SUPPRESS [ PRINTING ], after the text-name. The
      *> phrase acts on a listing alone (§2023:7.2.3.4 GR4), so the
      *> library text is copied with it, with the optional word and
      *> without it.
      *> Fails if the text that is not listed is not copied: the
      *> program has no item W-S and one line of output is missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23SUPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY S23SUPA SUPPRESS PRINTING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-S
           COPY S23SUPB SUPPRESS.
           DISPLAY "END"
           STOP RUN.
