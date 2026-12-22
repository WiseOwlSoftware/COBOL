      *>--- conformance-case
      *> id: 2002-GR-10-p1-2
      *> rules: [2002-GR-10-p1, 2014-GR-10.1-p1]
      *> accept: [2002, 2014]
      *> files: [zerounit.cbl]
      *> build: ["zerounit.cbl > ZEROUNIT", "{self}"]
      *> source-format: fixed
      *>---
      *> §2002:10 p1: "A structured compilation group consists of zero,
      *> one, or more compilation units that have been processed by text
      *> manipulation." The build step compiles zerounit.cbl, whose
      *> group holds no compilation unit after text manipulation (its
      *> only program is in a false >>IF branch). A compiler that
      *> requires at least one unit refuses that step and the case
      *> fails; one that lets the omitted program through compiles a
      *> unit that has no procedure and no end marker.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZUMAIN.
       PROCEDURE DIVISION.
           DISPLAY "ZERO UNITS ACCEPTED"
           STOP RUN.
