      *>--- conformance-case
      *> id: suite23_copy_suppress_copies_the_text
      *> rules: [GR-7.2.3.4-4]
      *> accept: {from: 2023}
      *> files: [S23SUPA.cpy, S23SUPB.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.4 GR4: "If the SUPPRESS phrase is specified,
      *> library text incorporated as a result of COPY statement
      *> processing is not listed." The phrase acts on the listing
      *> alone; whether there is one is the implementor's choice
      *> (§2023:7.3.18.3 GR1). The library text is incorporated all the
      *> same, with the optional word PRINTING and without it.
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
