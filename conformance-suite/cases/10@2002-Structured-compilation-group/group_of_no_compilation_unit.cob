      *>--- conformance-case
      *> id: group_of_no_compilation_unit
      *> rules: [2002-GR-10-p1, 2014-GR-10.1-p1, GR-10.1-p1, FMT-10.6.1,
      *>    2002-FMT-10.5.1, 2014-FMT-10.6.1]
      *> accept: {from: 2002}
      *> files: [ZEROUNG.cbl]
      *> compilations: [ZEROUNG.cbl, "{self}"]
      *> source-format: fixed
      *>---
      *> §2002:10: "A structured compilation group consists of zero,
      *> one, or more compilation units that have been processed by text
      *> manipulation."
      *> The first compilation is of a source text that has a comment
      *> and a compiler directive and no compilation unit. It is a group
      *> of zero units and shall be compiled without an error. The
      *> second is this program, a group of one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZEROUN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ONE UNIT"
           STOP RUN.
