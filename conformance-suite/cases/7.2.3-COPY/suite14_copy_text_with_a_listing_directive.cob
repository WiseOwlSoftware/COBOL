      *>--- conformance-case
      *> id: suite14_copy_text_with_a_listing_directive
      *> rules: [FMT-7.2.3.2, 2002-FMT-7.1.2.1, 2014-FMT-7.2.2.1]
      *> accept: {from: 2002}
      *> files: [LSTOFFA.cpy, LSTONB.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.2.2.1, §2002:7.1.2.1 and §2023:7.2.3.2: COPY of a text
      *> that itself holds a LISTING directive, the opposite of the one
      *> in effect for the COPY statement. Which lines are listed
      *> afterwards (§2014:7.2.2.3 GR5) no program can show.
      *> Fails if the directive is refused in library text, or if the
      *> text copied or the lines after the COPY statement are left out.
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
