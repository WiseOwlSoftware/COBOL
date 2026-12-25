      *>--- conformance-case
      *> id: push_all_saves_the_reference_format
      *> rules: [GR-7.3.20.4-3, GR-7.3.22.4-2]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.4 GR2: "If ALL is specified, the state of all of
      *> the directives other than EVALUATE, IF, PAGE, POP, or PUSH are
      *> saved." §2023:7.3.20.4 GR3: POP ALL restores "the state of all
      *> of the directives that were previously stored by a PUSH
      *> directive".
      *> After PUSH ALL the program goes to free form and lets a
      *> reference modification have the length zero. The first MOVE
      *> raises nothing. After POP ALL the reference format is fixed
      *> form again (a comment line with a sequence number), and
      *> REF-MOD-ZERO-LENGTH is off again, so the second MOVE raises
      *> EC-BOUND-REF-MOD (§2023:7.3.23.3 GR1) and the declarative
      *> runs.
      *> Fails if PUSH ALL or POP ALL leaves out the reference format
      *> or the REF-MOD-ZERO-LENGTH directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BPSH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4) VALUE "ABCD".
       01 T PIC X(4).
       01 N PIC 9 VALUE 0.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       D-P.
           DISPLAY "RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE S(1:2) TO T
       >>PUSH ALL
       >>REF-MOD-ZERO-LENGTH ON
       >>SOURCE FORMAT IS FREE
MOVE S(1:N) TO T
DISPLAY "FREE"
>>POP ALL
000100* A COMMENT LINE OF FIXED FORM
000200     DISPLAY "FIXED"
000300     MOVE S(1:N) TO T
           DISPLAY "END"
           STOP RUN.
