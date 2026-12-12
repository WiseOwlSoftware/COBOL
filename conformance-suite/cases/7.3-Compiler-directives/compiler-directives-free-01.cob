*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb941_push_pop_directive_state
*> rules: [GR-7.3.4-3, SR-7.3.20.3-3, GR-7.3.20.4-1, GR-7.3.20.4-2, GR-7.3.20.4-3, SR-7.3.22.3-3, GR-7.3.22.4-1, GR-7.3.22.4-2, GR-7.3.22.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB941 - >>PUSH (7.3.22) and >>POP (7.3.20) SAVE AND RESTORE directive
      *> state. Before PB941 both were parsed, screened and discarded, so every leg below
      *> printed the state written INSIDE the pushed region.
      *>
      *> THE RULES:
      *>   7.3.22.4 GR1 - "If directive-name is specified, the state of the directive
      *>                   is saved."
      *>   7.3.22.4 GR2 - "If ALL is specified, the state of all of the directives other
      *>                   than EVALUATE, IF, PAGE, POP, or PUSH are saved."
      *>   7.3.22.4 GR3 - "The effects of the directive being pushed remain active."
      *>   7.3.20.4 GR1 - a named POP restores that directive's state when a PUSH stored
      *>                   it and no POP has removed it; GR3 - POP ALL restores every
      *>                   directive "previously stored by a PUSH directive and ... not
      *>                   removed by a POP directive".
      *>   7.3.20.4 GR2 - a named POP with nothing stored is UNSUCCESSFUL: it restores
      *>                   nothing (the required warning is COBOL2297, pinned by
      *>                   unit:DirectiveStateStackTests).
      *> THE OBSERVATION: EC-OVERFLOW-STRING is nonfatal. 14.6.13.1.4: "If checking is
      *> not enabled, execution continues as if the exception did not occur"; if it is
      *> enabled, the applicable USE declarative runs (item 3) and execution continues.
      *> So OVF counts the STRING overflows that were CHECKED - one per checked STRING.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES:
      *>   L1 IN=0 OUT=1   TURN ON; PUSH ALL; TURN OFF -> unchecked (0). POP ALL
      *>                   restores ON (GR3) -> checked (1).
      *>   L2 IN=2 OUT=2   the MIRROR. TURN OFF; PUSH ALL; TURN ON -> checked (2). POP
      *>                   ALL restores OFF -> unchecked, still 2.
      *>   L3 A=2 B=3      NESTING. TURN ON; PUSH TURN (saves ON); TURN OFF; PUSH ALL
      *>                   (saves OFF); TURN ON; POP TURN restores the MOST RECENT save,
      *>                   OFF -> unchecked (2). POP ALL restores the older ON -> 3.
      *>   L4 C=4          POP TURN with every save already removed is unsuccessful
      *>                   (GR2): ON stays in force -> checked (4).
      *>   L5 D=RESTORED   DEFINE V AS 1; PUSH DEFINE; DEFINE V AS 2 OVERRIDE; POP
      *>                   DEFINE restores V = 1 (7.3.20.4 GR1: "all instances of that
      *>                   directive are restored"), so the >>IF V = 1 branch is kept.
      *>   L6 FREE-SEGMENT then L6 S=FIXED
      *>                   SOURCE FIXED; PUSH SOURCE saves FIXED; SOURCE FREE switches
      *>                   the following text (7.3.24.3 GR1); POP SOURCE restores FIXED,
      *>                   so the line after it - a sequence number in columns 1-6 and
      *>                   PB941ID in the identification area, columns 73-80 - is read
      *>                   in fixed form. Read as free form, PB941ID is an undefined
      *>                   DISPLAY operand and the program does not compile.
      *> Directives sit at COLUMN 8 (column 7 is the fixed-form indicator area). Every
      *> PUSH ALL / POP ALL stands between statements in the procedure division
      *> (7.3.20.3 SR3 / 7.3.22.3 SR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB941PP23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(3).
       01 OVF PIC 9 VALUE 0.
       01 T-IN PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-OVF SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D-OVF-P.
           ADD 1 TO OVF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> L1 - an enclosing ON survives a region that turns it OFF.
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       >>PUSH ALL
       >>TURN EC-OVERFLOW-STRING CHECKING OFF
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           MOVE OVF TO T-IN
       >>POP ALL
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           DISPLAY "L1 IN=" T-IN " OUT=" OVF
      *> L2 - the mirror: an enclosing OFF survives a region that turns it ON.
       >>TURN EC-OVERFLOW-STRING CHECKING OFF
       >>PUSH ALL
       >>TURN EC-OVERFLOW-STRING CHECKING ON
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           MOVE OVF TO T-IN
       >>POP ALL
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           DISPLAY "L2 IN=" T-IN " OUT=" OVF
      *> L3 - nesting: each POP removes the most recent save.
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       >>PUSH TURN
       >>TURN EC-OVERFLOW-STRING CHECKING OFF
       >>PUSH ALL
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       >>POP TURN
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           MOVE OVF TO T-IN
       >>POP ALL
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           DISPLAY "L3 A=" T-IN " B=" OVF
      *> L4 - an unsuccessful POP restores nothing.
       >>POP TURN
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           DISPLAY "L4 C=" OVF
      *> L5 - DEFINE: the compilation variable is restored.
       >>DEFINE V AS 1
       >>PUSH DEFINE
       >>DEFINE V AS 2 OVERRIDE
       >>POP DEFINE
       >>IF V = 1
           DISPLAY "L5 D=RESTORED"
       >>ELSE
           DISPLAY "L5 D=LOST"
       >>END-IF
      *> L6 - SOURCE FORMAT: the reference format is restored.
       >>SOURCE FIXED
       >>PUSH SOURCE
       >>SOURCE FREE
    DISPLAY "L6 FREE-SEGMENT"
       >>POP SOURCE
000100     DISPLAY "L6 S=FIXED"                                         PB941ID 
           GOBACK.
END PROGRAM PB941PP23.
*>--- test
*> id: pb1361-directive-after-program-text
*> rules: [SR-7.3.3-2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.3 SR2 "A compiler directive shall be preceded only by zero, one, or more space
*> characters." (kb/Work PB1361) In free form the whole line is the program-text area, so "000100 >>SOURCE"
*> is not a SOURCE FORMAT directive: the sequence number is program text and the line is rejected.
>>SOURCE FORMAT FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1361-NEG-DIGITS-BEFORE.
PROCEDURE DIVISION.
    DISPLAY "FREE".
000100 >>SOURCE FORMAT FIXED
    STOP RUN.
*>--- test
*> id: pb1365_turn_directive_inline_comment_is_legal
*> rules: [SR-7.3.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1365 - ISO 7.3.3 SR3: a directive may be followed by an optional
      *>   inline comment; only OTHER words after CHECKING ON|OFF [WITH
      *>   LOCATION] are refused (the negative pb1365-turn-directive-trailing-
      *>   word). This is the control: the same directive with a trailing
      *>   inline comment compiles and runs.
      *> cite.py --check 7.3.3 "may be followed only by space characters
      *>   and an optional inline comment" -> OK  7.3.3 3)
       >>TURN EC-ALL CHECKING OFF *> nothing else follows the phrase
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1365P.
       PROCEDURE DIVISION.
           DISPLAY "TURN-OK"
           GOBACK.
END PROGRAM PB1365P.
*>--- test
*> id: pb794-source-format-unknown
*> rules: [SR-7.3.3-3, FMT-7.3.24.2]
*> portable: unverified
*>---
      *> kb/Work PB794 - a >>SOURCE FORMAT operand that is neither FIXED nor FREE.
      *>
      *> ISO 7.3.24.2 general format (verified against the PRINTED page, folio 84):
      *>     >> SOURCE FORMAT IS { FIXED }
      *>                        { FREE  }
      *> SOURCE, FIXED and FREE are UNDERLINED (required words); FORMAT and IS are not, so
      *> per 5.2.3 they are optional words. The braces are a plain required choice, so
      *> exactly one of FIXED or FREE shall be written - UNKNOWN is a user-defined word the
      *> directive's syntax does not specify, which 7.3.3 SR6 forbids ("compiler-instruction
      *> is composed of compiler-directive words, system-names, and user-defined words AS
      *> SPECIFIED IN THE SYNTAX OF EACH DIRECTIVE"), and it selects no reference format, so
      *> 7.3.24.3 GR1 has no answer for the text that follows.
      *>
      *> The diagnostic is COBOL1911 - ONE producer for every directive whose operand is
      *> a closed word set, read off the source-format-directive-2002 row's directiveOperand
      *> column, never a per-directive code.
      *>
      *> reject-at omits 85: there the line draws COBOL0900 instead (the whole 7.3
      *> compiler-directive facility is a COBOL-2002 introduction), and an edition that has
      *> no compiler directives at all has nothing to say about this one's operand.
      *> The positive twin is 2023/pb794_directive_operands.
       >>SOURCE FORMAT UNKNOWN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB794NU.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb806-end-evaluate-trailing-word
*> rules: [SR-7.3.3-3, SR-7.3.13.3-7, FMT-7.3.13.2]
*> portable: unverified
*>---
*> 7.3.3 SR3 (cite.py --check 7.3.3 "may be followed only by space characters and an optional inline comment"
*> -> OK 3)): the general format writes >> END-EVALUATE with no operand, so a word after it is neither space nor comment.
*> kb/Work PB806. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB806N03.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>EVALUATE V
       >>WHEN 1
           DISPLAY "W1".
       >>END-EVALUATE JUNK
           STOP RUN.
*>--- test
*> id: pb806-end-if-trailing-word
*> rules: [SR-7.3.3-3, SR-7.3.16.3-5, FMT-7.3.16.2]
*> portable: unverified
*>---
*> 7.3.3 SR3 (cite.py --check 7.3.3 "may be followed only by space characters and an optional inline comment"
*> -> OK 3)): the general format writes >> END-IF with no operand, so a word after it is neither space nor comment.
*> kb/Work PB806. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB806N02.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "A".
       >>END-IF JUNK
           STOP RUN.
*>--- test
*> id: pb1365-turn-directive-trailing-word
*> rules: [SR-7.3.3-3, SR-7.3.3-4, SR-7.3.3-6, FMT-7.3.25.2]
*> portable: unverified
*>---
      *> kb/Work PB1365 - ISO 7.3.3 SR3: a compiler directive "may be
      *>   followed only by space characters and an optional inline
      *>   comment". TURN is a stage-owned directive: its word loop
      *>   stopped at CHECKING ON|OFF [WITH LOCATION] and never looked at
      *>   what followed, so JUNK below took effect in silence. It is now
      *>   COBOL0718.
      *> cite.py --check 7.3.3 "may be followed only by space characters
      *>   and an optional inline comment" -> OK  7.3.3 3)
       >>TURN EC-ALL CHECKING OFF JUNK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1365N.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb806-else-trailing-word
*> rules: [SR-7.3.3-3, SR-7.3.3-6, SR-7.3.16.3-3, SR-7.3.16.3-4, FMT-7.3.16.2]
*> portable: unverified
*>---
*> 7.3.3 SR3 (cite.py --check 7.3.3 "may be followed only by space characters and an optional inline comment"
*> -> OK 3)): the general format writes >> ELSE with no operand, so a word after it is neither space nor comment.
*> kb/Work PB806. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB806N01.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "A".
       >>ELSE JUNK
           DISPLAY "B".
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb794_directive_operands
*> rules: [SR-7.3.3-4, SR-7.3.3-5, SR-7.3.19.3-2, GR-7.3.19.4-1, FMT-7.3.9.2, FMT-7.3.18.2, FMT-7.3.19.2, FMT-7.3.20.2, FMT-7.3.22.2, FMT-7.3.24.2]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB794P23.
      *> kb/Work PB794 - the CONFORMING half of the compiler-directive operand rule, so the
      *> fix that made seven malformed spellings loud cannot have made the legal ones loud
      *> too. The negative twins are negative/pb794-source-format-unknown and
      *> negative/pb794-source-format-literal.
      *>
      *> WHAT IS EXERCISED, AND WHY EACH LINE IS CONFORMING:
      *>   7.3.3 SR3/SR4 - a compiler directive "may be followed only by space characters
      *>     and an optional inline comment", so every directive here carries one. Six
      *>     stages sliced their own operand and none of them knew that: >>PROPAGATE ON *> c
      *>     was REJECTED, and >>SOURCE FORMAT FIXED *> c was not recognized AT ALL, which
      *>     left the following segment to be read in the wrong reference format.
      *>   7.3.3 SR5 - the space after the >> indicator is optional; both spellings appear.
      *>   7.3.24.2 - FORMAT and IS are optional words (not underlined), FIXED and FREE are
      *>     required; both switches below are written with an inline comment on them.
      *>   7.3.18.2 - LISTING's ON is NOT underlined, so per 5.2.3 the ON alternative may be
      *>     selected with the word omitted: a bare >>LISTING is conforming (7.3.18.3 GR4/GR5
      *>     call this "specifying or implying the ON phrase"). 7.3.18.3 GR1 then makes the
      *>     directive a no-op here, because this compiler produces no source listing.
      *>   7.3.23.2 - likewise for REF-MOD-ZERO-LENGTH's ON. No reference modification is
      *>     written, so the implied ON changes nothing observable.
      *>   7.3.22.2 / 7.3.20.2 - PUSH and POP take { directive-name | ALL }; LISTING is a
      *>     compiler-directive name 7.3.22.3 SR1 admits (it excludes only EVALUATE, IF,
      *>     PAGE, POP and PUSH). 7.3.22.4 GR3 keeps the pushed directive's effect active
      *>     and 7.3.20.4 GR1 restores it, neither of which touches run-unit data.
      *>   7.3.9.2 - CALL-CONVENTION { COBOL | call-convention-name-1 }; COBOL is 7.3.9.3
      *>     GR1's default, so writing it changes nothing.
      *>   7.3.19.2 - PAGE takes optional comment-text-1, which 7.3.19.3 SR2 says is "not
      *>     checked syntactically"; 7.3.19.4 GR3 makes it a no-op with no listing.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC: every directive above is defined to have no
      *> effect on run-unit data or on the display device, so the three DISPLAYs report the
      *> unchanged W-N, one from each reference-format segment:
      *>   A=5   fixed-form segment (the file's initial format)
      *>   B=5   free-form segment, entered by the first >>SOURCE FORMAT switch
      *>   C=5   fixed-form again, after the second switch
      *> Directives sit at COLUMN 8 in the fixed segments (column 7 is the indicator area)
      *> and at column 1 in the free segment.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
       >>LISTING *> the ON phrase implied - 7.3.18.2 leaves ON un-underlined
       >>CALL-CONVENTION COBOL *> 7.3.9.3 GR1's own default
       >>PAGE PB794 - comment-text-1 is not checked syntactically (7.3.19.3 SR2)
           DISPLAY "A=" W-N
       >>PUSH LISTING *> a directive-name operand, 7.3.22.3 SR1
       >>POP LISTING *> and its restore, 7.3.20.4 GR1
       >>SOURCE FORMAT FREE *> switch the following segment to free form
DISPLAY "B=" W-N
>> SOURCE FORMAT IS FIXED *> 7.3.3 SR5: the space after >> is optional
       >>REF-MOD-ZERO-LENGTH *> the ON phrase implied - 7.3.23.2 leaves ON un-underlined
           DISPLAY "C=" W-N
           STOP RUN.
*>--- test
*> id: pb1365-turn-file-name-is-directive-word
*> rules: [SR-7.3.3-6, SR-7.3.25.3-1, FMT-7.3.25.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.25.2 general format, printed diagram (PDF page 115, rendered): CHECKING { ON [ WITH LOCATION ] | OFF } with
*> 7.3.25.3 SR1 (cite.py --check 7.3.25.3 "Any user-defined word that duplicates a compiler-directive word is interpreted as a
*> compiler-directive word rather than as file-name-1" -> OK 1)): ON is a 8.12 word, so after EC-I-O it is not file-name-1 and
*> the directive matches no format. kb/Work PB1365. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1365N01.
       PROCEDURE DIVISION.
       >>TURN EC-I-O ON CHECKING ON
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb1366-define-name-is-directive-word-off
*> rules: [SR-7.3.3-7, SR-7.3.11.3-1]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.11.3 SR1 (cite.py --check 7.3.11.3 "Compilation-variable-name-1 shall not be the same as a
*> compiler-directive word." -> OK 1)); 8.12 lists the words (cite.py --check 8.12 "The following words are reserved in
*> compiler directives" -> OK) and reserves every exception-name of 14.6.13.1 in the context of compiler directives;
*> 7.3.3 SR9 reserves IMP. kb/Work PB1366. Fixed form.
*> `>>DEFINE OFF AS 1` names a compiler-directive word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1366N01.
       PROCEDURE DIVISION.
       >>DEFINE OFF AS 1
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb1366-define-name-is-directive-word-imp
*> rules: [SR-7.3.3-9]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.11.3 SR1 (cite.py --check 7.3.11.3 "Compilation-variable-name-1 shall not be the same as a
*> compiler-directive word." -> OK 1)); 8.12 lists the words (cite.py --check 8.12 "The following words are reserved in
*> compiler directives" -> OK) and reserves every exception-name of 14.6.13.1 in the context of compiler directives;
*> 7.3.3 SR9 reserves IMP. kb/Work PB1366. Fixed form.
*> `>>DEFINE IMP AS 1` names a compiler-directive word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1366N03.
       PROCEDURE DIVISION.
       >>DEFINE IMP AS 1
           DISPLAY "A".
           STOP RUN.
