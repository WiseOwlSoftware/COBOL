      *>--- conformance-case
      *> id: pb7318-comment-line-before-identification-header
      *> rules: [1985-GR-IV.7.2.4-p1]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7318. §1985:IV.7.2.4 p1: "A comment line can appear as
      *> any line in a source program after the Identification Division
      *> header and as any line in library text of a COBOL library", so
      *> the comment lines above this program's header, this block among
      *> them, are outside the 1985 reference format. WiseOwl COBOL
      *> accepts them as a nonstandard extension (§1985:I.1.5.2.5.2: "An
      *> implementation that includes language elements in addition to
      *> the subset and levels of optional modules for which support is
      *> claimed meets the requirements of Standard COBOL"; the register
      *> row comment-line-before-identification-header, docs/CONFORMANCE.md
      *> section 3.2), and the warning mechanism the same paragraph
      *> requires, --flag-extensions, names them: COBOL2894 at 85 (the
      *> options and diagnostics files of this test). The program compiles
      *> and runs as written: a warning changes nothing, and the comment
      *> line after the header is standard. COBOL-2002 allows a comment
      *> line "as any line of a compilation group" (§2002:6.2.6.1 p1), so
      *> from 2002 the lines draw nothing (CommentLinePlacementTests).
       IDENTIFICATION DIVISION.
      * A COMMENT LINE AFTER THE HEADER IS STANDARD AT EVERY EDITION.
       PROGRAM-ID. CMTFIRST.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAN".
           STOP RUN.
