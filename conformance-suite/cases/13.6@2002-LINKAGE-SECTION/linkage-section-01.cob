      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-lk-call-using-access
      *> rules: [2002-GR-13.6.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.6.3 GR3 - "In a program definition, access to formal
      *> parameters and the returning item is guaranteed if and only if
      *> the program is to execute under the control of a CALL
      *> statement, and the CALL statement contains a USING phrase."
      *> G2LK02S is a program definition activated four times by a
      *> CALL that contains a USING phrase, once in each 2002 form that
      *> can carry one: format 1 (on-overflow) without and with its
      *> ON OVERFLOW phrase - a form 2023 removed - format 2
      *> (on-exception) with NOT ON EXCEPTION, and format 3
      *> (program-prototype) as CALL literal-1 AS NESTED, legal because
      *> G2LK02S is directly contained in G2LK04 (§2002:14.8.4.1,
      *> §2002:14.8.4.2 SR12 and SR13).  Each
      *> time the callee reads both formals (GOT ...), writes them and
      *> writes its returning item; the caller then shows what the
      *> callee wrote through each by-reference argument and the
      *> returning item (BACK ...).  Call 3 passes A1 BY CONTENT, so
      *> the callee reads BYCON but the caller's A1 keeps BYCON.
      *> The "undefined" leg (an operating-system activation) has no
      *> expectation and is not exercised; the implementor-defined leg
      *> (a non-COBOL activator) is a .NET host, documented in
      *> DOC-A.1-116 and outside a COBOL source program.
      *> Fails if a formal does not read the argument, if a write to a
      *> by-reference formal or the returning item is lost, if the
      *> ON OVERFLOW form is refused or takes its overflow branch, or if
      *> the by-content argument is changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LK04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(5) VALUE "HELLO".
       01 A2 PIC 9(3) VALUE 7.
       01 R1 PIC X(4) VALUE "....".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "G2LK02S" USING A1 A2 RETURNING R1
           DISPLAY "BACK1 " A1 " " A2 " " R1
           MOVE "HELLO" TO A1
           MOVE "...." TO R1
           CALL "G2LK02S" USING BY REFERENCE A1 A2 RETURNING R1
               ON OVERFLOW DISPLAY "OVERFLOW"
           END-CALL
           DISPLAY "BACK2 " A1 " " A2 " " R1
           MOVE "BYCON" TO A1
           MOVE "...." TO R1
           CALL "G2LK02S" USING BY CONTENT A1 BY REFERENCE A2
               RETURNING R1
               ON EXCEPTION DISPLAY "EXCEPTION"
               NOT ON EXCEPTION DISPLAY "NOT EXCEPTION"
           END-CALL
           DISPLAY "BACK3 " A1 " " A2 " " R1
           MOVE "HELLO" TO A1
           MOVE "...." TO R1
           CALL "G2LK02S" AS NESTED USING A1 A2 RETURNING R1
               NOT ON EXCEPTION DISPLAY "NOT EXCEPTION4"
           END-CALL
           DISPLAY "BACK4 " A1 " " A2 " " R1
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LK02S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 P1 PIC X(5).
       01 P2 PIC 9(3).
       01 RT PIC X(4).
       PROCEDURE DIVISION USING P1 P2 RETURNING RT.
       MAIN-S.
           ADD 1 TO N1
           DISPLAY "GOT" N1 " " P1 " " P2
           MOVE "WORLD" TO P1
           ADD 1 TO P2
           MOVE "RTN" TO RT
           MOVE N1 TO RT(4:1)
           GOBACK.
       END PROGRAM G2LK02S.
       END PROGRAM G2LK04.
      *>--- test
      *> id: g2-lk-value-implicit-initialize
      *> rules: [2002-GR-13.6.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.6.3 GR5 - "A data-item format or table format VALUE
      *> clause specified in the linkage section is ignored except in
      *> the execution of an explicit or implicit INITIALIZE statement."
      *> The implicit leg: LB is a based item of the linkage section
      *> (§2002:13.6.2 SR4), with a data-item format VALUE on LBX and a
      *> table format VALUE on LBT.  ALLOCATE LB INITIALIZED initializes
      *> the storage "as if an INITIALIZE data-name-1 WITH FILLER ALL TO
      *> VALUE THEN TO DEFAULT statement were executed" (§2002:14.8.3.3
      *> GR7), an implicit INITIALIZE, so both VALUEs take effect:
      *> LB=[LKVPQ].  The storage is then overwritten ([.....]) and an
      *> explicit INITIALIZE LB ALL TO VALUE restores [LKVPQ].
      *> The explicit leg on a formal and the "corresponding formal
      *> parameter" initial value are g2-value-linkage-initialize.
      *> Fails if a linkage VALUE is not applied by the implicit or the
      *> explicit INITIALIZE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LK02.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LB BASED.
           05 LBX PIC X(3) VALUE "LKV".
           05 LBT PIC X OCCURS 2
              VALUES ARE "P" "Q" FROM (1) TO (2).
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE LB INITIALIZED
           DISPLAY "ALLOCATED=[" LB "]"
           MOVE "....." TO LB
           DISPLAY "MOVED=[" LB "]"
           INITIALIZE LB ALL TO VALUE
           DISPLAY "INITIALIZED=[" LB "]"
           GOBACK.
       END PROGRAM G2LK02.
      *>--- test
      *> id: g2-linkage-section-placement
      *> rules: [2002-SR-13.6.2-1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:13.6.2 SR1 - "The linkage section may be specified in a
      *> program definition, function definition, method definition,
      *> program prototype definition, or function prototype
      *> definition." All five source elements here own a LINKAGE
      *> SECTION, and each definition's formal parameters are used.
      *> The prototypes precede every other source unit
      *> (§2002:10.5.2 SR1) and match their definitions' signatures
      *> (§2002:10.5.2 SR2, SR3). By reference "the activated runtime
      *> element operates as if the formal parameter occupies the same
      *> storage area as the argument" (§2002:14.1.3 GR8):
      *>   P=21  program G2LK01S (prototype G2LK01S) adds 1 to its
      *>         formal PA; the caller's X (VALUE 20) is that storage
      *>   F=42  function G2LK01F (prototype G2LK01F) returns FA * 2
      *>         with FA = X = 21
      *>   M=63  method TRIPLE of class G2LK01C returns MA * 3, MA = 21
      *> The refused placements (a factory or instance definition) are
      *> the twin's pb1251-factory-linkage and pb1251-object-linkage.
      *> Why each leg can fail: a LINKAGE SECTION is refused in one of
      *> the five elements, a prototype is not matched to its
      *> definition, or a formal is not bound to its argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LK01S IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PA PIC 99.
       PROCEDURE DIVISION USING PA.
       END PROGRAM G2LK01S.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2LK01F IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 FA PIC 99.
       01 FR PIC 99.
       PROCEDURE DIVISION USING FA RETURNING FR.
       END FUNCTION G2LK01F.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2LK01F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 FA PIC 99.
       01 FR PIC 99.
       PROCEDURE DIVISION USING FA RETURNING FR.
           COMPUTE FR = FA * 2.
           GOBACK.
       END FUNCTION G2LK01F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LK01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2LK01C
           PROGRAM G2LK01S
           FUNCTION G2LK01F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2LK01C.
       01 X PIC 99 VALUE 20.
       01 Y PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           CALL G2LK01S USING X.
           DISPLAY "P=" X.
           COMPUTE Y = FUNCTION G2LK01F(X).
           DISPLAY "F=" Y.
           INVOKE G2LK01C "NEW" RETURNING O.
           INVOKE O "TRIPLE" USING X RETURNING Y.
           DISPLAY "M=" Y.
           STOP RUN.
       END PROGRAM G2LK01.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LK01S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PA PIC 99.
       PROCEDURE DIVISION USING PA.
           ADD 1 TO PA.
           GOBACK.
       END PROGRAM G2LK01S.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2LK01C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TRIPLE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 MA PIC 99.
       01 MR PIC 99.
       PROCEDURE DIVISION USING MA RETURNING MR.
           COMPUTE MR = MA * 3.
       END METHOD TRIPLE.
       END OBJECT.
       END CLASS G2LK01C.
      *>--- test
      *> id: g2lk01-function-formal-call-overflow-returning
      *> rules: [2002-SR-13.6.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.6.2 SR5 - "A formal parameter of a function shall not
      *>   be used as a receiving operand." Reached through the 2002-only
      *>   (archaic) CALL format 1, ON OVERFLOW: §2002:14.8.4.2 SR9
      *>   "Identifier-3 is a receiving operand", so RETURNING P-X stores
      *>   into the function's formal parameter P-X. Expected: refused
      *>   (COBOL2747) at the CALL line. P-R is the returning item, not a
      *>   formal parameter, so MOVE 1 TO P-R is legal. Legal twin with a
      *>   working-storage receiver: g2lk03_function_archaic_receivers_local.
      *> Fails if: the receiving-operand check misses CALL ... RETURNING
      *>   in the ON OVERFLOW format.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2LK01.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-X     PIC 9(4).
       01  P-R     PIC 9(5).
       PROCEDURE DIVISION USING P-X RETURNING P-R.
           CALL "G2NOSUCH" RETURNING P-X ON OVERFLOW CONTINUE END-CALL.
           MOVE 1 TO P-R.
           GOBACK.
       END FUNCTION G2LK01.
      *>--- test
      *> id: g2lk02-function-formal-move-high-value
      *> rules: [2002-SR-13.6.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.6.2 SR5 - "A formal parameter of a function shall not
      *>   be used as a receiving operand." Reached through the 2002-only
      *>   (archaic) MOVE of an alphanumeric figurative constant to a
      *>   numeric item, which §2002:14.8.24.2 SR5 leaves legal (only
      *>   SPACE is barred from a numeric receiver); §2002:14.8.24.2 SR4
      *>   "Identifier-2 is a receiving operand", so MOVE HIGH-VALUE TO
      *>   P-X stores into the formal parameter P-X. Expected: refused
      *>   (COBOL2747) at the MOVE line. Legal twin with a working-storage
      *>   receiver: g2lk03_function_archaic_receivers_local.
      *> Fails if: the receiving-operand check misses the figurative-
      *>   constant-to-numeric MOVE form.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2LK02.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-X     PIC 9(4).
       01  P-R     PIC 9(5).
       PROCEDURE DIVISION USING P-X RETURNING P-R.
           MOVE HIGH-VALUE TO P-X.
           MOVE 1 TO P-R.
           GOBACK.
       END FUNCTION G2LK02.
      *>--- test
      *> id: g2lk03_function_archaic_receivers_local
      *> rules: [2002-SR-13.6.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.6.2 SR5 - "A formal parameter of a function shall not
      *>   be used as a receiving operand." POSITIVE HALF for the two
      *>   2002-only statement forms the negatives g2lk01 / g2lk02 use:
      *>   the same CALL ... RETURNING ... ON OVERFLOW and MOVE of an
      *>   alphanumeric figurative constant (ALL "7") TO a numeric item,
      *>   with a WORKING-STORAGE receiver W-N, are
      *>   accepted in a function; the formal P-X is only READ and the
      *>   returning item P-R (not a formal parameter) is stored into.
      *>   This shows the refusals are the SR5 check and not a refusal
      *>   of the statement forms.
      *> DERIVATION: G2NOSUCH cannot be located, so §2002:14.8.4.3 GR3g
      *>   "control is transferred to imperative-statement-1": W-F
      *>   becomes "O". MOVE ALL "7" TO W-N is legal (§2002:14.8.24.2
      *>   SR5 bars only SPACE; table 18: category alphanumeric), and
      *>   every character is a digit, so no EC-DATA-INCOMPATIBLE
      *>   (§2002:14.8.24.3 GR4); W-N is never shown. P-R = P-X + 1
      *>   = 41 + 1 = 42, PIC 9(5) -> 00042; the caller's N stays 0041.
      *> Fails if: either form is refused in a function, the ON OVERFLOW
      *>   branch is not taken (R=00000), or the formal is written.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2LK03F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-N     PIC 9(4).
       01  W-F     PIC X VALUE "N".
       LINKAGE SECTION.
       01  P-X     PIC 9(4).
       01  P-R     PIC 9(5).
       PROCEDURE DIVISION USING P-X RETURNING P-R.
           CALL "G2NOSUCH" RETURNING W-N
               ON OVERFLOW MOVE "O" TO W-F
           END-CALL.
           MOVE ALL "7" TO W-N.
           IF W-F = "O"
               COMPUTE P-R = P-X + 1
           ELSE
               MOVE 0 TO P-R
           END-IF.
           GOBACK.
       END FUNCTION G2LK03F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LK03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2LK03F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N       PIC 9(4) VALUE 41.
       01  R       PIC 9(5).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION G2LK03F (N).
           DISPLAY "R=" R " N=" N.
           GOBACK.
       END PROGRAM G2LK03.
