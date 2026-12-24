*>--- conformance-case
*> id: pb9145-group-usage-national-below-usage-index
*> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.18.29.3 SR3 (2002: 13.16.27.2, 2014: 13.18.29.2): "All
      *> elementary items subordinate to the subject of the entry shall be
      *> explicitly or implicitly described as usage national."
      *> ISO 13.18.60.4 GR1 (2002: 13.16.58.3, 2014: 13.18.60.3) applies the
      *> USAGE clause of G to each elementary item in G, so E is described
      *> as usage index, and no rule gives the nearer clause precedence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9145N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE INDEX.
          03 M GROUP-USAGE NATIONAL.
             05 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNREACHABLE"
           STOP RUN.
