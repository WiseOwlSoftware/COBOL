      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1355_library_text_literal
      *> rules: [GR-7.2.3.4-1, FMT-7.2.3.2, DOC-A.1-40, SR-7.2.3.3-4, SR-7.2.3.3-5]
      *> accept: [2002, 2014, 2023]
      *> files: [pb1355c.txt]
      *> portable: unverified
      *> constructs: [copy-literal-name-2002]
      *>---
      *> kb/Work PB1355 / PB1601 - literal-1 of the COPY statement names
      *> the library text by its VALUE (the DOC-A.1-40 determination in
      *> docs/CONFORMANCE.md, GnuCOBOL's order). RULES (each run through
      *> scripts/spec/cite.py --check):
      *>   7.2.3.4 1) "Text-name-1 or literal-1 identifies the library
      *>     text to be processed by the COPY statement"     -> OK 1)
      *>   7.2.3.2 the general format: COPY { text-name-1 | literal-1 }
      *>     [ { OF | IN } { library-name-1 | literal-2 } ] ...
      *> The literal forms are a COBOL-2002 introduction (constructs row
      *> copy-literal-name-2002, VCR row 7.44, derived): ANSI X3.23-1985's
      *> COPY names its text by a user-defined word only, so the 85 twin
      *> pb1601-copy-literal-name-below-2002 draws COBOL0900.
      *> The runner names this directory as a --copy search path.
      *> EXPECTED OUTPUT, DERIVED (why the leg can fail):
      *>   [TXT] literal-1 "pb1355c.txt" contains a period, so it is
      *>         tried only as spelled; a name tried with the suffix
      *>         list would find no pb1355c.txt.cpy and the COPY would
      *>         draw the library-not-found error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1355LIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "pb1355c.txt".
       PROCEDURE DIVISION.
           DISPLAY "[" PB1355C-V "]"
           GOBACK.
       END PROGRAM PB1355LIT.
      *>--- test
      *> id: pb1355_library_text_located
      *> rules: [SR-7.2.3.3-3, GR-7.2.3.4-1, GR-7.2.3.4-2, GR-7.2.3.4-3, DOC-A.1-40]
      *> accept: [2002, 2014, 2023]
      *> files: [pb1355a.cpy, pb1355a.cbl, pb1355lib/pb1355b.cpy, pb1355b.cpy, pb1355lib/pb1355d.cbl, pb1355lib/pb1355d.cob]
      *> portable: unverified
      *> constructs: [copy-unqualified-text-name-2002]
      *>---
      *> kb/Work PB1355 - locating library text (the DOC-A.1-40
      *> determination in docs/CONFORMANCE.md, GnuCOBOL's order).
      *> RULES (each run through scripts/spec/cite.py --check):
      *>   7.2.3.4 1) "Text-name-1 or literal-1 identifies the library
      *>     text to be processed by the COPY statement"     -> OK 1)
      *>   7.2.3.4 2) "Library-name-1 names a resource that shall be
      *>     available to the compiler and shall provide access to
      *>     the library text"                                -> OK 2)
      *>   7.2.3.4 3) "The implementor defines the mechanism for
      *>     identifying the default COBOL library"           -> OK 3)
      *>   7.2.3.3 SR3 "Within one COBOL library, each text-name
      *>     shall be unique"                                  -> OK
      *> The runner names this directory as a --copy search path.
      *> The literal-1 leg (a name with a period, "pb1355c.txt") is
      *> pb1355_library_text_literal: a literal library-text name is a
      *> COBOL-2002 introduction (constructs row copy-literal-name-2002,
      *> kb/Work PB1601), so this program names its texts by word.
      *> It is not a COBOL-85 program: COPY pb1355a names no library
      *> while pb1355lib is also available, which §1985:XII.2.3 SR1
      *> forbids (constructs row copy-unqualified-text-name-2002,
      *> kb/Work PB5473); 2002 lets the default library's text go
      *> unqualified.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [CPY] pb1355a.cpy and pb1355a.cbl both sit here; the name
      *>         is tried with .CPY .CBL .COB .cpy .cbl .cob in that
      *>         order, so the .cpy text IS PB1355A.
      *>   [LIB] COPY pb1355b OF pb1355lib: the library is the
      *>         subdirectory pb1355lib, and the text is located in it
      *>         alone - a pb1355b.cpy beside this program holds DFLT.
      *>   [CBL] pb1355lib holds pb1355d.cbl and pb1355d.cob: .CBL/.cbl
      *>         is tried before .COB/.cob, so the text is the .cbl one
      *>         (the old '' .cpy .cob .cbl order took the .cob: COB).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1355LOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY pb1355a.
       COPY pb1355b OF pb1355lib.
       COPY pb1355d IN pb1355lib.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY "[" PB1355A-V "]"
           DISPLAY "[" PB1355B-V "]"
           DISPLAY "[" PB1355D-V "]"
           GOBACK.
       END PROGRAM PB1355LOC.
