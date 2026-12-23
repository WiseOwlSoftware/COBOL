      *>--- conformance-case
      *> id: pb7908-copy-replacing-constant-entry-refused
      *> rules: [SR-7.2.1-p2]
      *> files: [PB7908V.cpy]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> kb/Work PB7908 - an element that shall be correct as written
      *> is not made correct by a replacing action.
      *> 7.2.1: "The following elements and the separators required to
      *> distinguish them shall be syntactically correct in the initial
      *> source text and library text: ... alphanumeric, boolean, and
      *> national literals ... constant entries specifying a FROM
      *> phrase". COBOL-2002 7.1 and COBOL-2014 7.2 say the same.
      *> The library text PB7908V holds a constant entry with :V: where
      *> the format prints compilation-variable-name-1 (13.10.2). The
      *> REPLACING phrase would write VV there, but the entry shall be
      *> correct in the library text, so WiseOwl refuses it. The control
      *> is pb7908_replace_correct_elements.
       >>DEFINE VV AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7908CPY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY PB7908V REPLACING ==:V:== BY ==VV==.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
