      *>--- conformance-case
      *> id: suite14_copy_text_with_a_listing_directive
      *> rules: [GR-7.2.3.4-5, 2002-GR-7.1.2.3-5, 2014-GR-7.2.2.3-5]
      *> accept: {from: 2002}
      *> files: [LSTOFFA.cpy, LSTONB.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.2.2.3 GR5: "At the completion of copying the library
      *> text into the compilation group, the LISTING directive that
      *> is in effect for the COPY statement itself is considered to
      *> be in effect, regardless of any LISTING directives in the
      *> library text."
      *> Whether there is a source listing at all is the implementor's
      *> (§2014:7.3.16.2 GR1), so no program can show what is listed.
      *> The library texts hold the directive opposite to the one in
      *> effect for each COPY statement; each is accepted there, and
      *> the text copied and the lines after the COPY statement are
      *> compiled as if there were no directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CPLST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>LISTING ON
       COPY LSTOFFA.
       01 AFTER-OFF PIC X(9) VALUE "AFTER OFF".
       >>LISTING OFF
       COPY LSTONB.
       01 AFTER-ON PIC X(8) VALUE "AFTER ON".
       >>LISTING ON
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY IN-OFF
           DISPLAY AFTER-OFF
           DISPLAY IN-ON
           DISPLAY AFTER-ON
           STOP RUN.
