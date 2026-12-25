*>--- conformance-case
*> id: copy_nested_five_levels
*> rules: [GR-7.2.3.4-7, 2014-SR-7.2.2.2-1, 2014-GR-7.2.2.3-7, GR-7.2.3.4-12,
*>    SR-7.2.3.3-1]
*> accept: {from: 2014}
*> files: [r34lvl2.cpy, r34lvl3.cpy, r34lvl4.cpy, r34lvl5.cpy, r34lvl6.cpy]
*> source-format: free
*>---
      *> kb/Work R34's legal half - 7.2.3.4 GR12: without REPLACING, library text may contain COPY
      *> statements and "the implementation shall support nesting of at least 5 levels, including
      *> the first COPY statement in the sequence". This chain is five COPY statements:
      *> the one here of r34lvl2, then those of r34lvl3, r34lvl4, r34lvl5 and r34lvl6 (the declaring copybook). The ILLEGAL half -
      *> the same nesting UNDER a REPLACING phrase (GR10) - draws COBOL1640 and is pinned by
      *> CopyReplacingNestedCopyTests, unit-side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R34NEST5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY r34lvl2.
       PROCEDURE DIVISION.
           DISPLAY L5-VAR.
           STOP RUN.
