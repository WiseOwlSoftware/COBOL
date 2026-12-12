      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002_fi_debug_lines_on
      *> rules: [2002-SR-6.1.2.1-1, 2002-SR-6.1.2.1-2, 2002-SR-6.1.2.1-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Floating indicators on 2002 debugging lines, WITH DEBUGGING
      *> MODE. A debugging line's program-text area may hold comments
      *> and floating indicators (§2002:6.2.3 "when the indicator area
      *> contains a debugging indicator, a continuation indicator, or a
      *> source indicator"), and a fixed D line becomes a ">>D" line
      *> (§2002:6.4 step 5), so each rule below reaches D and >>D lines.
      *> §2002:6.1.2.1 SR1 - "a space is implied immediately following
      *> a floating comment indicator": "*>X. DISPLAY "BAD"" on the D2
      *> and F4 lines is a comment indicator and comment-text
      *> (§2002:6.2.6.2 "All characters following the floating comment
      *> indicator up to margin R are comment-text"); a scanner that
      *> read "*>X." as one character-string, or ran BAD, fails.
      *> §2002:6.1.2.1 SR2 - an inline comment preceded by a separator
      *> space is accepted on a D line (D1, D2) and a >>D line (F3, F4).
      *> §2002:6.1.2.1 SR4 - a floating literal continuation indicator
      *> continues an alphanumeric (ABCD), a national (N-OK) and a
      *> boolean (B-OK) literal begun on a D line, each by one form;
      *> the continuation is appended after the opening quotation
      *> symbol of the next line (§2002:6.4 step 9), so a dropped or
      *> misplaced piece prints N-BAD / B-BAD or fails to compile.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FI01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN PIC N(4) VALUE N"NATL".
       01 WB PIC 1(4) VALUE B"1001".
       PROCEDURE DIVISION.
      D    DISPLAY "D1" *> an inline comment on a fixed debugging line
      D    DISPLAY "D2" *>X. DISPLAY "BAD"
           >>D DISPLAY "F3" *> an inline comment on a >>D line
           >>D DISPLAY "F4" *>X. DISPLAY "BAD"
      D    DISPLAY "AB"-
           "CD"
      D    IF WN = N"NA"-
           "TL" DISPLAY "N-OK" ELSE DISPLAY "N-BAD" END-IF
      D    IF WB = B"10"-
           "01" DISPLAY "B-OK" ELSE DISPLAY "B-BAD" END-IF
           DISPLAY "MAIN".
           GOBACK.
       END PROGRAM G2FI01.
      *>--- test
      *> id: g2002-fi-debug-comment-after-continuation
      *> rules: [2002-SR-6.1.2.1-2]
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR2b - the floating comment indicator of an inline
      *> comment may be specified wherever a separator space may be,
      *> except "following a floating literal continuation indicator".
      *> The D line below continues "AB" with the floating indicator
      *> and then writes an inline comment after it; the continuation
      *> line is a source line, so SR2b is the only rule violated. The
      *> accepted forms are run by g2002_fi_debug_lines_on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FI03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
      D    DISPLAY "AB"- *> an inline comment after "-
           "CD"
           STOP RUN.
      *>--- test
      *> id: g2002-fi-debug-two-continuation-forms
      *> rules: [2002-SR-6.1.2.1-4]
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR4 - "A given literal shall not be continued with
      *> more than one form of continuation." The literal begun on the
      *> D line is continued first by the floating indicator ("AB"-)
      *> and then, on the unterminated "CD line, by a fixed continuation
      *> line (column 7 hyphen): two forms on one literal of a debugging
      *> logical line. No line carries both indicators, so SR5 is not
      *> reached. One form per literal is run by g2002_fi_debug_lines_on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FI04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
      D    DISPLAY "AB"-
           "CD
      -    "EF"
           STOP RUN.
      *>--- test
      *> id: g2002_fi_debug_lines_off
      *> rules: [2002-SR-6.1.2.1-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> The same text as g2002_fi_debug_lines_on WITHOUT DEBUGGING
      *> MODE. §2002:6.2.7 "a debugging line has the characteristics of
      *> a comment line if the WITH DEBUGGING MODE clause is not
      *> specified"; the floating continuations append "CD", "TL" and
      *> "01" lines to the >>D logical line begun on the D line
      *> (§2002:6.4 steps 4, 5 and 9), so the whole continued logical
      *> line is a debugging line and only MAIN is displayed.
      *> A continuation not joined to the debugging line (§2002:6.4
      *> step 9) leaves "CD", "TL" or "01" as stray source text that
      *> fails to compile.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FI02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN PIC N(4) VALUE N"NATL".
       01 WB PIC 1(4) VALUE B"1001".
       PROCEDURE DIVISION.
      D    DISPLAY "D1" *> an inline comment on a fixed debugging line
      D    DISPLAY "D2" *>X. DISPLAY "BAD"
           >>D DISPLAY "F3" *> an inline comment on a >>D line
           >>D DISPLAY "F4" *>X. DISPLAY "BAD"
      D    DISPLAY "AB"-
           "CD"
      D    IF WN = N"NA"-
           "TL" DISPLAY "N-OK" ELSE DISPLAY "N-BAD" END-IF
      D    IF WB = B"10"-
           "01" DISPLAY "B-OK" ELSE DISPLAY "B-BAD" END-IF
           DISPLAY "MAIN".
           GOBACK.
       END PROGRAM G2FI02.
      *>--- test
      *> id: g2002-fi-debug-floating-on-fixed-continuation
      *> rules: [2002-SR-6.1.2.1-5]
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR5 - "A floating literal continuation indicator
      *> shall not be specified on a line that contains a fixed literal
      *> continuation indicator." The fixed continuation line (column 7
      *> hyphen) continues the literal begun on the D line, closes it
      *> ("CD"), then begins a second literal "EF" and continues it
      *> with the floating indicator. Each literal is continued by one
      *> form only (SR4 is met); the floating indicator on the fixed
      *> continuation line is the only violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FI05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
      D    DISPLAY "AB
      -    "CD" "EF"-
           "GH"
           STOP RUN.
      *>--- test
      *> id: g2-floating-debugging-indicator-after-spaces-mode
      *> rules: [2002-SR-6.1.2.1-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR7 - "A floating debugging indicator may be
      *> preceded on a line only by zero or more space characters": the
      *> granted form, accepted. §2002:6.1.2 - >>D is "a debugging line
      *> when followed by at least one space character". §2002:12.2.4.3
      *> GR4 - with DEBUGGING MODE "all debugging lines are compiled as
      *> if the debugging indicator was replaced by three spaces".
      *> [D-ZERO]     >>D first in the program-text area (column 8: no
      *>              space of the program-text area before it). A >>D
      *>              not read as a debugging indicator fails the
      *>              compile; a debugging line dropped as a comment
      *>              loses D-ZERO.
      *> [D-SPACES]   >>D after thirteen spaces: the same, at any depth.
      *> BEFORE/AFTER pin the ordinary lines around them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FDI01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "BEFORE".
       >>D DISPLAY "D-ZERO".
                    >>D DISPLAY "D-SPACES".
           DISPLAY "AFTER".
           GOBACK.
       END PROGRAM G2FDI01.
      *>--- test
      *> id: g2-floating-debugging-indicator-after-text-refused
      *> rules: [2002-SR-6.1.2.1-7]
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR7 - "A floating debugging indicator may be
      *> preceded on a line only by zero or more space characters": a
      *> >>D after the program text DISPLAY "A" on the same line is no
      *> debugging line, and the line is refused at the '>'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FDI03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A" >>D DISPLAY "B".
           STOP RUN.
      *>--- test
      *> id: g2-floating-debugging-indicator-on-continuation-line-refused
      *> rules: [2002-SR-6.1.2.1-8]
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR8 - "A floating debugging indicator shall not
      *> be specified on a line that contains a fixed debugging indicator
      *> or a fixed continuation indicator": >>D on a line whose
      *> indicator area holds the fixed continuation indicator '-'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FDI05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A"
      -    >>D DISPLAY "D".
           STOP RUN.
      *>--- test
      *> id: g2-floating-debugging-indicator-on-fixed-debugging-line-refused
      *> rules: [2002-SR-6.1.2.1-8]
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR8 - "A floating debugging indicator shall not
      *> be specified on a line that contains a fixed debugging indicator
      *> or a fixed continuation indicator": >>D on a line whose
      *> indicator area holds the fixed debugging indicator D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FDI04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P1.
      D>>D DISPLAY "D".
           STOP RUN.
