      *>--- conformance-case
      *> id: 2002-DOC-B_1-148
      *> rules: [2002-DOC-B.1-148, 2014-DOC-A.1-165]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2002-DOC-B.1-148: no code-name-2 is provided (DOC-A.1-184/185),
      *> so a national ALPHABET naming any code-name is refused
      *> (§2002:12.2.6, code-name-2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCN148.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NALF FOR NATIONAL IS EBCDIC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
