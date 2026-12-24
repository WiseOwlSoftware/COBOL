      *>--- conformance-case
      *> id: 2002-GR-D_2_1-3
      *> rules: [2002-GR-D.2.1-3, 2014-GR-B.3.1-T1.3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: Folding ЖЯЁ to жяё (Annex D) applies only if the
      *> Cyrillic letters are extended letters, which depends on the
      *> implementor's compile-time coded character set. GnuCOBOL takes
      *> the UTF-8 bytes as word characters without Cyrillic case
      *> mapping ('жяё' is not defined), so the expected OK is not
      *> portable.
      *> §2002:D.2.1 GR3 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CYRCASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ЖЯЁ PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY жяё.
           STOP RUN.
