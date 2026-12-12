      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2ev01_copy_operand_forms
      *> rules: [2002-GR-7.2.10.3-1]
      *> accept: [2002]
      *> files: [g2ev01cb.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.2.10.3 GR1 - "Any text words in text-1 or text-2 that
      *>   do not form a compiler directive line are subject to the
      *>   matching and replacing rules of the COPY statement and the
      *>   REPLACE statement." The 2002 COPY REPLACING operands include
      *>   literal-3, word-1 and text-1 (an identifier, §2002:7.1.2.2
      *>   SR9), each matched as pseudo-text of its own text-words
      *>   (§2002:7.1.2.3 GR9), and "A debugging indicator shall be
      *>   treated as if it did not appear in the line" (§2002:7.1.2.3
      *>   GR10c), so text-words on a debugging line in the EVALUATE
      *>   text are matched too.
      *> Support file: g2ev01cb.cpy holds >>EVALUATE 2 / >>WHEN 2 whose
      *>   text-1 uses "OLD-LIT3", OLDWD, OLDA OF OLDG and a D line with
      *>   "OLD-DLINE"; its WHEN OTHER text-2 is omitted (GR4).
      *> EXPECTED OUTPUT, DERIVED:
      *>   GR1-LIT3-OK    literal-3 "OLD-LIT3" BY literal-4 in text-1.
      *>   W1-OK          word-1 OLDWD BY word-2 NEWWD: the MOVE and the
      *>                  DISPLAY name NEWWD (OLDWD is not declared, so
      *>                  a missed replacement fails the compile).
      *>   TX-OK          text-1 OLDA OF OLDG BY text-2 NEWA OF NEWG.
      *>   GR1-DLINE-OK   the D line is compiled (WITH DEBUGGING MODE,
      *>                  §2002:6.2.7) and its literal was replaced.
      *> The WHEN OTHER text-2 ("OLD-LIT3" again) is omitted, so the
      *> literal appears once only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EV01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. G2-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEWWD PIC X(5).
       01 NEWG.
          05 NEWA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY g2ev01cb REPLACING "OLD-LIT3" BY "GR1-LIT3-OK"
                                   OLDWD BY NEWWD
                                   OLDA OF OLDG BY NEWA OF NEWG
                                   "OLD-DLINE" BY "GR1-DLINE-OK".
           GOBACK.
       END PROGRAM G2EV01.
      *>--- test
      *> id: g2ev05_other_debugging_lines
      *> rules: [2002-GR-7.2.10.3-5, 2002-GR-7.2.10.3-9, 2002-GR-7.2.10.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.10.3 GR5 (format 1) and GR9 (format 2) - "If no WHEN
      *>   phrase evaluates to TRUE, all lines of text-2 associated with
      *>   the WHEN OTHER phrase, if specified, are included in the
      *>   resultant text. All lines of text-1 associated with other
      *>   WHEN phrases are omitted from the resultant text."
      *>   In 2002 text-1 and text-2 "may be any kind of source lines"
      *>   (§2002:7.2.10.2 SR8), so they may be debugging lines; an
      *>   included debugging line stays one and, WITH DEBUGGING MODE
      *>   specified, is compiled (§2002:6.2.7), while an omitted one
      *>   never reaches the resultant text.
      *> §2002:7.2.10.3 GR1 - text words of text-2 are subject to the
      *>   REPLACE statement; "A debugging indicator shall be treated as
      *>   if it did not appear in the line" (§2002:7.1.3.3 GR8c).
      *> EXPECTED OUTPUT, DERIVED:
      *>   F1-OTH-DLINE-REPLACED  format 1: 9 matches no WHEN, so the
      *>                          WHEN OTHER D line is included (GR5)
      *>                          and REPLACE acted on G2TAG (GR1).
      *>   F1-OTH-SRC             format 1 text-2 ordinary line (GR5).
      *>   F2-OTH-DLINE           format 2: 1 = 2 is FALSE, the WHEN
      *>                          OTHER D line is included (GR9).
      *>   F2-OTH-SRC             format 2 text-2 ordinary line (GR9).
      *> No line containing BAD: the WHEN text-1 lines, D lines among
      *> them, are omitted (GR5, GR9 second sentence).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EV05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. G2-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE ==G2TAG== BY =="F1-OTH-DLINE-REPLACED"==.
       >>EVALUATE 9
       >>WHEN 1
      D    DISPLAY "F1-W1-DLINE-BAD"
           DISPLAY "F1-W1-SRC-BAD"
       >>WHEN OTHER
      D    DISPLAY G2TAG
           DISPLAY "F1-OTH-SRC"
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN 1 = 2
      D    DISPLAY "F2-W1-DLINE-BAD"
           DISPLAY "F2-W1-SRC-BAD"
       >>WHEN OTHER
      D    DISPLAY "F2-OTH-DLINE"
           DISPLAY "F2-OTH-SRC"
       >>END-EVALUATE
           GOBACK.
       END PROGRAM G2EV05.
      *>--- test
      *> id: g2ev08_text_debugging_lines
      *> rules: [2002-SR-7.2.10.2-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.10.2 SR8 - "Text-1 and text-2 may be any kind of
      *>   source lines, including compiler directives. Text-1 and
      *>   text-2 may consist of multiple lines." In 2002 the kinds of
      *>   source line include debugging lines, by a fixed debugging
      *>   indicator (D or d) or the floating debugging indicator >>D
      *>   ("a debugging line when followed by at least one space
      *>   character", §2002:6.1.2). Every text-1 and text-2 below is
      *>   multi-line and mixes D, d and >>D lines, source lines and a
      *>   nested >>IF directive; all must be ACCEPTED.
      *> With WITH DEBUGGING MODE an included debugging line is compiled:
      *>   only without it does "a debugging line [have] the
      *>   characteristics of a comment line" (§2002:6.2.7).
      *> EXPECTED OUTPUT, DERIVED:
      *>   EVALUATE 3: 3 is not in 1 THRU 2; WHEN 3 is TRUE, so "all lines
      *>   of text-1 associated with that WHEN phrase are included in the
      *>   resultant text" (§2002:7.2.10.3 GR4) and the others omitted:
      *>     EV1-W2-DLINE, EV1-W2-SRC, EV1-W2-FLOAT, EV1-W2-LOWER-D, and
      *>     EV1-W2-NESTED-DLINE from the nested >>IF 1 = 1 text-1
      *>     (§2002:7.2.13.3 GR2).
      *>   EVALUATE "AB": no WHEN matches, so "all lines of text-2
      *>   associated with the WHEN OTHER phrase ... are included"
      *>   (§2002:7.2.10.3 GR5): EV2-OTH-FLOAT, EV2-OTH-DLINE.
      *>   EVALUATE TRUE: WHEN 2 = 2 is TRUE: EV3-W1-FLOAT, EV3-W1-DLINE.
      *> How each leg can fail: refusing a debugging line or a nested
      *> directive in the text fails the compile; a debugging line kept
      *> from an omitted text prints a *-BAD line; an included one lost
      *> (or made a comment) drops its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EV08.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. G2-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE 3
       >>WHEN 1 THRU 2
      D    DISPLAY "EV1-W1-DLINE-BAD"
       >>D DISPLAY "EV1-W1-FLOAT-BAD"
       >>WHEN 3
      D    DISPLAY "EV1-W2-DLINE"
           DISPLAY "EV1-W2-SRC"
       >>D DISPLAY "EV1-W2-FLOAT"
      d    DISPLAY "EV1-W2-LOWER-D"
       >>IF 1 = 1
      D    DISPLAY "EV1-W2-NESTED-DLINE"
       >>ELSE
      D    DISPLAY "EV1-W2-NESTED-BAD"
       >>END-IF
       >>WHEN OTHER
      D    DISPLAY "EV1-OTH-DLINE-BAD"
       >>D DISPLAY "EV1-OTH-FLOAT-BAD"
       >>END-EVALUATE
       >>EVALUATE "AB"
       >>WHEN "XY"
       >>D DISPLAY "EV2-W1-FLOAT-BAD"
       >>WHEN OTHER
       >>D DISPLAY "EV2-OTH-FLOAT"
      D    DISPLAY "EV2-OTH-DLINE"
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN 2 = 2
       >>D DISPLAY "EV3-W1-FLOAT"
      D    DISPLAY "EV3-W1-DLINE"
       >>WHEN OTHER
      D    DISPLAY "EV3-OTH-DLINE-BAD"
       >>END-EVALUATE
           GOBACK.
       END PROGRAM G2EV08.
