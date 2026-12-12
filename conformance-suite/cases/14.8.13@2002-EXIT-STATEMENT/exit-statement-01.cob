      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2exi01_exit_simple_perform_procedure
      *> rules: [2002-FMT-14.8.13.1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.13.1 - the formats of the EXIT statement that need no
      *> activation: Format 1 "EXIT", Format 5 "EXIT PERFORM [ CYCLE ]",
      *> Format 6 "EXIT { PARAGRAPH | SECTION }" (rendered page 468:
      *> CYCLE is optional, PARAGRAPH/SECTION a choice). Formats 2-4 are
      *> g2exi02..g2exi04. Each accepted form also does what its rule
      *> says (cite.py --check OK on each):
      *>  §2002:14.8.13.3 GR10 CYCLE "causes control to be passed to an
      *>   implicit CONTINUE statement immediately preceding the
      *>   END-PERFORM phrase": I=2 is skipped, the loop goes on.
      *>  §2002:14.8.13.3 GR9 EXIT PERFORM "causes control to be passed to
      *>   an implicit CONTINUE statement immediately following the
      *>   END-PERFORM phrase": I=4 leaves with I still 4.
      *>  §2002:14.8.13.3 GR11 EXIT PARAGRAPH: "PARA NOT REACHED" never.
      *>  §2002:14.8.13.3 GR1 "Such an EXIT statement has no other effect
      *>   on the compilation or execution": P-EXIT ends the PERFORM THRU
      *>   range, and falling into P-EXIT2 continues into P-NEXT.
      *>  §2002:14.8.13.3 GR12 EXIT SECTION: control goes past X-2.
      *> Expected: LOOP 1, LOOP 3, AFTER-LOOP 4, PARA IN, P-A, THRU BACK,
      *> FELL INTO P-NEXT, SECTION IN, SECTION BACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXI01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       PROCEDURE DIVISION.
       M-SEC SECTION.
       M-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               IF I = 2
                   EXIT PERFORM CYCLE
               END-IF
               IF I = 4
                   EXIT PERFORM
               END-IF
               DISPLAY "LOOP " I
           END-PERFORM
           DISPLAY "AFTER-LOOP " I
           PERFORM P-PARA
           PERFORM P-A THRU P-EXIT
           DISPLAY "THRU BACK"
           GO TO P-EXIT2.
       P-PARA.
           DISPLAY "PARA IN"
           EXIT PARAGRAPH
           DISPLAY "PARA NOT REACHED".
       P-A.
           DISPLAY "P-A".
       P-EXIT.
           EXIT.
       P-EXIT2.
           EXIT.
       P-NEXT.
           DISPLAY "FELL INTO P-NEXT"
           PERFORM X-SEC
           DISPLAY "SECTION BACK"
           STOP RUN.
       X-SEC SECTION.
       X-1.
           DISPLAY "SECTION IN"
           EXIT SECTION
           DISPLAY "SECTION NOT REACHED".
       X-2.
           DISPLAY "X-2 NOT REACHED".
      *>--- test
      *> id: pb5715_exit_program_global_declarative_range
      *> rules: [2002-GR-14.8.13.3-2]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.13.3 GR2 - "If an EXIT statement is executed within
      *>   the range of a declarative procedure whose USE statement
      *>   contains the GLOBAL phrase and that USE statement is
      *>   specified in the same function, method, or program as the
      *>   function format, method format, or program format EXIT
      *>   statement respectively, the EC-FLOW-GLOBAL-EXIT exception
      *>   condition is set to exist." (§2014:14.9.13.3 GR2 the same.)
      *>   §2023 states no rule that sets it (docs/conformance/3/
      *>   D-GLOBAL-EXIT.md). The rule row is a 2002 one, so the test
      *>   is accepted at 2002; the program ends the same way at 2014.
      *> LEGAL SHAPE: §2002:14.8.13.2 SR2 bars EXIT PROGRAM in a GLOBAL
      *>   declarative itself and §2002:14.8.45.2 SR3 bars a reference
      *>   from a declarative to a nondeclarative procedure, so the
      *>   GLOBAL declarative D-GLOB PERFORMs the paragraph of another,
      *>   other declarative section D-EX (§2002:14.8.45.2 SR4), and
      *>   the EXIT PROGRAM there executes within D-GLOB's range. The
      *>   callee G5715B is a called program, so the EXIT PROGRAM is the
      *>   returning one (§2002:14.8.13.3 GR6).
      *> D-GLOB runs for the READ at end of file (no AT END phrase,
      *>   §2002:14.8.45.3 GR6). EC-FLOW-GLOBAL-EXIT is Fatal
      *>   (§2002:14.5.12.1.5); checking is on and D-FLOW applies, so
      *>   (§2002:14.5.12.1.2 GR2) D-FLOW is executed; its STOP RUN
      *>   is not a normal completion (§2002:14.5.12.1.1 GR1).
      *> DERIVATION.
      *>   IN-DECL 10 - the READ at end (status 10) runs D-GLOB.
      *>   IN-EXIT-P - D-GLOB's PERFORM enters D-EX's paragraph.
      *>   FLOW EC-FLOW-GLOBAL-EXIT - the EXIT PROGRAM sets the
      *>     condition: one that did not would return to the caller,
      *>     which would display SUB-BACK.
      *>   No AFTER-EXIT, BACK-IN-DECL, AFTER-READ or SUB-BACK: the
      *>     EXIT PROGRAM is interrupted, D-FLOW runs and its STOP RUN
      *>     ends the run.
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G5715A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "G5715B".
           DISPLAY "SUB-BACK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G5715B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g5715b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 WS-EC PIC X(19).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FLOW SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-GLOBAL-EXIT.
       D-FLOW-P.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EC
           DISPLAY "FLOW " WS-EC.
           STOP RUN.
       D-GLOB SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-GLOB-P.
           DISPLAY "IN-DECL " FS.
           PERFORM D-EX-P.
           DISPLAY "BACK-IN-DECL".
       D-EX SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-G5715.
       D-EX-P.
           DISPLAY "IN-EXIT-P".
           EXIT PROGRAM.
           DISPLAY "AFTER-EXIT".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY "AFTER-READ " FS.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM G5715B.
       END PROGRAM G5715A.
      *>--- test
      *> id: pb5715_exit_program_main_global_declarative_is_continue
      *> rules: [2002-GR-14.8.13.3-2]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.13.3 GR5 - in a program not under the control of a
      *>   calling runtime element EXIT PROGRAM is treated as CONTINUE and
      *>   "No exception condition is raised", so GR2's EC-FLOW-GLOBAL-EXIT
      *>   is not set here although the EXIT PROGRAM executes within the
      *>   range of a GLOBAL declarative (the contrast of
      *>   pb5715_exit_program_global_declarative_range, a called program).
      *> DERIVATION: IN-DECL 10 (READ at end runs D-GLOB), IN-EXIT-P, then
      *>   the EXIT PROGRAM continues: AFTER-EXIT, BACK-IN-DECL; the run
      *>   goes on: AFTER-READ 10.
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rmain.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-GLOB SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-GLOB-P.
           DISPLAY "IN-DECL " FS.
           PERFORM D-EX-P.
           DISPLAY "BACK-IN-DECL".
       D-EX SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-RMAIN.
       D-EX-P.
           DISPLAY "IN-EXIT-P".
           EXIT PROGRAM.
           DISPLAY "AFTER-EXIT".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY "AFTER-READ " FS.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5715_flow_global_exit_refused_85
      *> rules: [2002-GR-14.8.13.3-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.13.3 GR2 sets EC-FLOW-GLOBAL-EXIT, an exception
      *>   condition of the exception model COBOL-2002 introduced
      *>   (§2002:14.5.12.1); COBOL-85 has no exception conditions and
      *>   no >>TURN directive to enable their checking (§2002:7.2.19),
      *>   so the source is refused at the directive. Beside the
      *>   accepted case pb5715_exit_program_global_declarative_range.
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G5715C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
           STOP RUN.
       END PROGRAM G5715C.
      *>--- test
      *> id: g2_exit_program_main_is_continue
      *> rules: [2002-GR-14.8.13.3-5]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.13.3 GR5 - "If the EXIT PROGRAM statement is
      *>   executed in a program that is not under the control of a
      *>   calling runtime element, the EXIT PROGRAM statement is
      *>   treated as if it were a CONTINUE statement. No exception
      *>   condition is raised even if the RAISING phrase is specified."
      *> G2EXT06 is the run unit's first program, so nothing calls it.
      *> EXPECTED (derived): the plain EXIT PROGRAM is a CONTINUE, so A
      *>   is followed by B; the EXIT PROGRAM RAISING EXCEPTION
      *>   EC-SIZE-OVERFLOW is also a CONTINUE, so C follows; and no
      *>   exception condition is raised, so the declarative D1, which
      *>   checking (TURN ... CHECKING ON) would run for a raised
      *>   EC-SIZE-OVERFLOW, never prints DECL-RAN.
      *> FAILS IF: either EXIT PROGRAM ends the program (B or C lost),
      *>   or the RAISING phrase raises EC-SIZE-OVERFLOW (DECL-RAN
      *>   appears or the run ends abnormally).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXT06.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
       D1-P.
           DISPLAY "DECL-RAN".
       END DECLARATIVES.
       M SECTION.
       M1.
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
           DISPLAY "A".
           EXIT PROGRAM.
           DISPLAY "B".
           EXIT PROGRAM RAISING EXCEPTION EC-SIZE-OVERFLOW.
           DISPLAY "C".
           STOP RUN.
       END PROGRAM G2EXT06.
      *>--- test
      *> id: g2exi02_exit_program_called
      *> rules: [2002-GR-14.8.13.3-6, 2002-FMT-14.8.13.1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.13.3 GR6 - "The execution of an EXIT PROGRAM statement
      *> causes the executing program to terminate, and control to return
      *> to the calling statement. If a RETURNING phrase is specified in
      *> the procedure division header of the program containing the EXIT
      *> statement, the value in the data item referenced by that
      *> RETURNING phrase becomes the result of the program activation."
      *> "The state of the calling runtime element is not altered ...
      *> except that the contents of data items ... shared between the
      *> calling runtime element and the called program may have been
      *> changed." For an initial program "an implicit CANCEL statement
      *> referencing that program is executed upon return", and "the
      *> exception condition that is specified in the RAISING phrase
      *> exists after the execution of that implicit CANCEL statement"
      *> (cite.py --check OK on each quotation, GR6).
      *> XPSUB IS INITIAL, its C starts at 0 and is incremented once per
      *> activation. Call 1 (mode 0): C=1, RES 11, plain EXIT PROGRAM
      *>  (Format 2): R=11 (the result), S=5 (the shared BY REFERENCE item
      *>  the callee changed), K=7 (not shared: unaltered); SUB-NEVER is
      *>  never shown (the program terminated).
      *> Call 2 (mode 1): C=1 again (the CANCEL leaves it in its initial
      *>  state), RES 22, EXIT PROGRAM RAISING EXCEPTION EC-USER-IX: the
      *>  condition exists in the caller, whose checking is enabled, so
      *>  DECL-IX runs (§2002:14.8.13.3 GR3); EC-USER-* is non-fatal
      *>  (§2002:14.5.12.1 "All user-defined exception conditions shall
      *>  be non-fatal") and the declarative completes normally, so
      *>  "execution continues as specified in the statement for normal
      *>  execution" (§2002:14.5.12.1.3): the CALL stores the result,
      *>  R=22, then DONE.
       >>TURN EC-USER-IX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXI02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(2) VALUE 0.
       01 S  PIC 9 VALUE 0.
       01 K  PIC 9 VALUE 7.
       01 M0 PIC 9 VALUE 0.
       01 M1 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-IX.
       D1P.
           DISPLAY "DECL-IX".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           CALL "G2EXI02S" USING BY CONTENT M0 BY REFERENCE S
               RETURNING R
           DISPLAY "R=" R " S=" S " K=" K
           CALL "G2EXI02S" USING BY CONTENT M1 BY REFERENCE S
               RETURNING R
           DISPLAY "R=" R
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM G2EXI02.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXI02S IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 MODE-X PIC 9.
       01 SH     PIC 9.
       01 RES    PIC 9(2).
       PROCEDURE DIVISION USING MODE-X SH RETURNING RES
           RAISING EC-USER-IX.
       P1.
           ADD 1 TO C
           DISPLAY "C=" C
           MOVE 5 TO SH
           IF MODE-X = 0
               MOVE 11 TO RES
               EXIT PROGRAM
           END-IF
           MOVE 22 TO RES
           EXIT PROGRAM RAISING EXCEPTION EC-USER-IX
           DISPLAY "SUB-NEVER".
       END PROGRAM G2EXI02S.
      *>--- test
      *> id: g2exi03_exit_method_returning
      *> rules: [2002-GR-14.8.13.3-7, 2002-FMT-14.8.13.1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.13.3 GR7 - "The execution of an EXIT METHOD statement
      *> causes the executing method to terminate, and control to return
      *> to the invoking statement. If a RETURNING phrase is present in
      *> the containing method definition, the value in the data item
      *> referenced by the RETURNING phrase becomes the result of the
      *> method invocation." (cite.py --check OK, GR7). Format 3 plain
      *> EXIT METHOD (§2002:14.8.13.1).
      *>   M=04   GETV moves 4 to RES then EXIT METHOD; the later MOVE 97
      *>          and M-NEVER are never executed, so the result is 04.
      *>   W=08   GETW executes EXIT METHOD inside a PERFORMed paragraph:
      *>          the METHOD terminates (not just the PERFORM), so W-NEVER
      *>          and the MOVE 99 after the PERFORM never run.
      *>   NR-IN, NR-BACK  NORET has no RETURNING phrase: EXIT METHOD
      *>          returns control to the INVOKE, which goes on to NR-BACK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2EXI03C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(2).
       PROCEDURE DIVISION RETURNING RES.
       P1.
           MOVE 4 TO RES
           EXIT METHOD.
           MOVE 97 TO RES
           DISPLAY "M-NEVER".
       END METHOD GETV.
       METHOD-ID. GETW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(2).
       PROCEDURE DIVISION RETURNING RES.
       P1.
           PERFORM P2
           MOVE 99 TO RES
           DISPLAY "W-NEVER".
       P2.
           MOVE 8 TO RES
           EXIT METHOD.
       END METHOD GETW.
       METHOD-ID. NORET.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "NR-IN"
           EXIT METHOD.
           DISPLAY "NR-NEVER".
       END METHOD NORET.
       END OBJECT.
       END CLASS G2EXI03C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXI03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2EXI03C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C USAGE OBJECT REFERENCE G2EXI03C.
       01 W PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2EXI03C "NEW" RETURNING C
           INVOKE C "GETV" RETURNING W
           DISPLAY "M=" W
           INVOKE C "GETW" RETURNING W
           DISPLAY "W=" W
           INVOKE C "NORET"
           DISPLAY "NR-BACK"
           STOP RUN.
       END PROGRAM G2EXI03.
      *>--- test
      *> id: g2-exit-function-result
      *> rules: [2002-GR-14.8.13.3-8]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.13.3 GR8 - "The execution of an EXIT FUNCTION
      *>   statement causes the executing function to terminate, and
      *>   control to return to the activating statement. The value in
      *>   the data item referenced by the RETURNING phrase in the
      *>   containing function definition becomes the result of the
      *>   function activation."
      *> §2002:14.8.13.2 SR9 - "An EXIT FUNCTION statement may be
      *>   specified only in a function procedure division": both are
      *>   in FUNCTION-ID source elements.
      *> DERIVATION of every .out line:
      *>   R1=07   G2XF1 moves 7 to RES and executes EXIT FUNCTION; the
      *>           function terminates, so MOVE 99 and G2XF1-NEVER do not
      *>           run, and RES (7) is the result.
      *>   R2=08   the activating statement is the COMPUTE: control
      *>           returns into it with the result 7, then + 1.
      *>   R3=08   G2XF2 with argument 8: N > 5, so RES = 8 and the EXIT
      *>           FUNCTION inside the IF terminates the function before
      *>           MOVE 0 TO RES.
      *>   R4=00   G2XF2 with argument 3: the IF is false, MOVE 0 runs and
      *>           the function ends at its end; result 0.
      *>   DONE    control returned to the activating program each time.
      *> CAN FAIL: an EXIT FUNCTION that ran on (R1=99, R3=00 or a NEVER
      *>   line), a lost RETURNING value (R1=00), or control not
      *>   returning to the activating COMPUTE (R2 wrong or missing).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2XF1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(2).
       PROCEDURE DIVISION RETURNING RES.
       P1.
           MOVE 7 TO RES.
           EXIT FUNCTION.
           MOVE 99 TO RES.
           DISPLAY "G2XF1-NEVER".
       END FUNCTION G2XF1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2XF2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N   PIC 9(2).
       01 RES PIC 9(2).
       PROCEDURE DIVISION USING N RETURNING RES.
       P1.
           IF N > 5
               MOVE N TO RES
               EXIT FUNCTION
           END-IF.
           MOVE 0 TO RES.
       END FUNCTION G2XF2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2XFMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2XF1
           FUNCTION G2XF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W  PIC 9(2).
       01 A8 PIC 9(2) VALUE 8.
       01 A3 PIC 9(2) VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION G2XF1 TO W.
           DISPLAY "R1=" W.
           COMPUTE W = FUNCTION G2XF1 + 1.
           DISPLAY "R2=" W.
           MOVE FUNCTION G2XF2 (A8) TO W.
           DISPLAY "R3=" W.
           MOVE FUNCTION G2XF2 (A3) TO W.
           DISPLAY "R4=" W.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM G2XFMAIN.
      *>--- test
      *> id: g2_exit_alone_in_paragraph
      *> rules: [2002-SR-14.8.13.2-1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.13.2 SR1 - "The EXIT statement shall appear in a
      *>   sentence by itself that shall be the only sentence in the
      *>   paragraph." The two admitted positions, each accepted and
      *>   run: P1-EXIT and S2-X are named paragraphs whose only
      *>   sentence is EXIT; S3 SECTION is followed directly by EXIT,
      *>   which by §2002:14.3.2 ("if the paragraph-name is omitted, one
      *>   or more successive sentences following the procedure division
      *>   header or a section header") is an unnamed paragraph whose
      *>   only sentence is EXIT.
      *> §2002:14.8.13.3 GR1 - "An EXIT statement serves only to enable
      *>   the user to assign a procedure-name to a given point in a
      *>   procedure division. Such an EXIT statement has no other
      *>   effect on the compilation or execution."
      *> EXPECTED (derived): PERFORM P1 THRU P1-EXIT prints P1 and
      *>   returns at the end of P1-EXIT; PERFORM S2 prints S2-A and
      *>   passes the EXIT in S2-X with no effect; PERFORM S3 passes the
      *>   unnamed EXIT paragraph with no effect and prints S3-B; then
      *>   DONE.
      *> FAILS IF: either position is refused (SR1 read too narrowly,
      *>   e.g. the unnamed paragraph after a section header is not
      *>   counted as a paragraph), or EXIT transfers control (a missing
      *>   S2-A or S3-B line, or a lost return).
      *> The refusal leg of SR1 at 2002 is
      *>   conformance:cases/14.9.14-EXIT/pb397-exit-not-alone
      *>   (COBOL2966).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXT07.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           PERFORM P1 THRU P1-EXIT.
           PERFORM S2.
           PERFORM S3.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P1".
       P1-EXIT.
           EXIT.
       S2 SECTION.
       S2-A.
           DISPLAY "S2-A".
       S2-X.
           EXIT.
       S3 SECTION.
           EXIT.
       S3-B.
           DISPLAY "S3-B".
      *>--- test
      *> id: g2-exit-section-outside-section
      *> rules: [2002-SR-14.8.13.2-11]
      *> portable: unverified
      *>---
      *> NEGATIVE. §2002:14.8.13.2 SR11 - "The EXIT statement with the
      *>   SECTION phrase may be specified only in a section." The
      *>   procedure division below has paragraphs and no section, so
      *>   EXIT SECTION shall be refused (COBOL0827). The accepted form
      *>   is g2_exit_section_in_section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN11.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "M".
           EXIT SECTION.
       P1.
           DISPLAY "P1" STOP RUN.
      *>--- test
      *> id: g2_exit_section_in_section
      *> rules: [2002-SR-14.8.13.2-11]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.13.2 SR11 - "The EXIT statement with the SECTION
      *>   phrase may be specified only in a section." The granted form:
      *>   EXIT SECTION in paragraph P1 of section S1, accepted and run.
      *>   The refusal is g2-exit-section-outside-section (COBOL0827).
      *> §2002:14.8.13.3 GR12 - "The execution of an EXIT SECTION
      *>   statement causes control to be passed to an unnamed empty
      *>   paragraph immediately following the last paragraph of the
      *>   current section, preceding any return mechanisms for that
      *>   section."
      *> EXPECTED (derived): PERFORM S1 prints IN-S1; EXIT SECTION skips
      *>   P1-TAIL and the whole of P2, reaches the end of S1, and the
      *>   PERFORM's return mechanism resumes at DISPLAY "BACK".
      *> FAILS IF: EXIT SECTION is refused inside a section, or P1-TAIL
      *>   or NOT-REACHED is printed, or BACK is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXT05.
       PROCEDURE DIVISION.
       S0 SECTION.
       M0.
           PERFORM S1.
           DISPLAY "BACK".
           STOP RUN.
       S1 SECTION.
       P1.
           DISPLAY "IN-S1".
           EXIT SECTION.
           DISPLAY "P1-TAIL".
       P2.
           DISPLAY "NOT-REACHED".
      *>--- test
      *> id: g2-exit-function-in-global-declarative
      *> rules: [2002-SR-14.8.13.2-2]
      *> portable: unverified
      *>---
      *> NEGATIVE. §2002:14.8.13.2 SR2 - "The EXIT statement shall not
      *>   be specified in a declarative procedure for which the GLOBAL
      *>   phrase is specified in the associated USE statement." The
      *>   rule names the EXIT statement, every format of it: EXIT
      *>   FUNCTION in the GLOBAL declarative of a function shall be
      *>   refused (COBOL2102), as EXIT PROGRAM and GOBACK are. The
      *>   accepted form is g2_exit_function_ends_function.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2EXN2F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2exn2f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(10).
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           EXIT FUNCTION.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 7 TO R
           EXIT FUNCTION.
       END FUNCTION G2EXN2F.
