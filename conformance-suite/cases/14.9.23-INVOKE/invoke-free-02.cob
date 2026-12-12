*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6353_unchecked_oo_method_raises_no_condition
*> rules: [GR-14.9.23.4-7, DOC-A.1-102]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB6353 - an INVOKE of a method no class provides, whose EC-OO-METHOD checking is NOT
      *> enabled raises no exception condition, so the ACTIVATING element, which has checking
      *> enabled, never sees one.
      *>   cite.py: OK 14.9.23.4 GR7b "If the method is not found or the resources necessary to
      *>   execute the method are not available, the EC-OO-METHOD exception condition is set to exist".
      *>   cite.py: OK 14.6.13.1.1 "If no exception is detected during the execution of a statement
      *>   or if checking for an exception that occurs is not enabled, no exception condition is
      *>   raised".
      *> MAIN enables EC-OO-METHOD (its CALL statement is the activating element, with a USE
      *> declarative that would RESUME AT NEXT STATEMENT); SUB does not, and invokes a method on
      *> a universal object reference whose class implements no such method. The standard names no outcome for the
      *> unchecked INVOKE, and an INVOKE has no method to proceed with, so the
      *> implementor-defined one here is to END the run unit, as for the other unchecked
      *> violations (kb/Work PB6298).
      *> Expected: "BEFORE CALL" is displayed, then the run unit ends. Each leg fails alone: the
      *> declarative's "HANDLED" appears if the stop names the condition to MAIN's guard (the
      *> defect); "SUB CONTINUED" or "AFTER CALL" appears if anything resumes.
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6353MMAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "BEFORE CALL"
           CALL "P6353MSUB"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM P6353MMAIN.

       >>TURN EC-OO-METHOD CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6353MSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6353MC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       SUB-P.
           INVOKE P6353MC "NEW" RETURNING U
           INVOKE U "NOPE"
           DISPLAY "SUB CONTINUED"
           GOBACK.
       END PROGRAM P6353MSUB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6353MC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       PING-P.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS P6353MC.
*>--- test
*> id: oo_method_args
*> rules: [GR-14.9.23.4-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:11.7/§2023:14.9.23 — INVOKE … USING … RETURNING: an OO instance method that takes a parameter,
      *> mutates per-instance OBJECT data, and returns a value. Two independent objects prove per-instance state:
      *> each ACC accumulates its OWN balance (the whole point of the per-instance ProgramState model).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOARGS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE ACC.
       01 A2 USAGE OBJECT REFERENCE ACC.
       01 AMT PIC 9(4) VALUE 0.
       01 R   PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE ACC "NEW" RETURNING A1.
           INVOKE ACC "NEW" RETURNING A2.
           MOVE 10 TO AMT.
           INVOKE A1 "ADDTO" USING AMT RETURNING R.
           DISPLAY "A1=" R.
           MOVE 100 TO AMT.
           INVOKE A2 "ADDTO" USING AMT RETURNING R.
           DISPLAY "A2=" R.
           MOVE 5 TO AMT.
           INVOKE A1 "ADDTO" USING AMT RETURNING R.
           DISPLAY "A1=" R.
           GOBACK.
       END PROGRAM OOARGS.

       IDENTIFICATION DIVISION.
       CLASS-ID. ACC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. ADDTO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-AMT PIC 9(4).
       01 LK-RES PIC 9(4).
       PROCEDURE DIVISION USING LK-AMT RETURNING LK-RES.
       MAIN.
           ADD LK-AMT TO BAL.
           MOVE BAL TO LK-RES.
       END METHOD ADDTO.
       END OBJECT.
       END CLASS ACC.
*>--- test
*> id: pb1136-invoke-receiver-not-object-reference
*> rules: [SR-14.9.23.3-1]
*> portable: unverified
*>---
      *> ISO §2023:14.9.23.3 SR1: "Identifier-1 shall be an object reference."
      *> X5 is PIC X(5), so the INVOKE is refused under SR1 - the diagnostic
      *> used to print SR3 (the object-class-name rule).  kb/Work PB1136.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X5 PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE X5 "GREET".
           STOP RUN.
       END PROGRAM PB1136N1.
*>--- test
*> id: pb1136-invoke-null-by-value-alphanumeric
*> rules: [SR-14.9.23.3-1, SR-14.9.23.3-15]
*> portable: unverified
*>---
      *> ISO §2023:14.9.23.3 SR15: "If identifier-5 or its corresponding formal parameter is specified with the BY
      *> VALUE phrase, identifier-5 shall be of class message-tag, numeric, object or pointer." Through the
      *> predefined NULL no method, and so no formal parameter, exists, but the rule reads the operand alone:
      *> BY VALUE X (class alphanumeric) is refused through NULL exactly as through a typed receiver.
      *> kb/Work PB1136.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136NV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE NULL "PING" USING BY VALUE X.
           STOP RUN.
       END PROGRAM PB1136NV.
*>--- test
*> id: pb1136-invoke-null-identifier-2
*> rules: [SR-14.9.23.3-1, SR-14.9.23.3-7, SR-8.4.3.7.3-2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.23.3 SR7: "Identifier-2 may be specified only when identifier-1 is a universal object
      *> reference." The predefined NULL is an object reference (SR1) but §2023:8.4.3.7.3 SR2 says it "is not a
      *> universal object reference", so a method name held in a data item is refused through it, while
      *> INVOKE NULL with literal-1 is legal (pb1136_invoke_null_receiver). kb/Work PB1136.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MN PIC X(4) VALUE "PING".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE NULL MN.
           STOP RUN.
       END PROGRAM PB1136N7.
*>--- test
*> id: pb1136_invoke_null_receiver
*> rules: [SR-14.9.23.3-1, SR-8.4.3.7.3-2, GR-14.9.23.4-5]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO 1989:2023 §2023:14.9.23 — the predefined NULL as INVOKE's identifier-1 (kb/Work PB1136).
      *>   SR1: "Identifier-1 shall be an object reference."
      *>   §2023:8.4.3.7.3 SR2: "NULL is implicitly described as class object and category object reference, and is not a
      *>   universal object reference" — so every INVOKE below is legal source: SR4's a)-i) name descriptions NULL
      *>   does not have, SR6 (no BY CONTENT / BY VALUE) is the universal receiver's, and no formal parameter exists
      *>   for SR5 or SR18 to compare an argument with. It used to be a compile-time warning COBOL1756 and a
      *>   run-time NotImplemented abort.
      *>   §2023:14.9.23.4 GR5: "If identifier-1 is null, the EC-OO-NULL exception condition is set to exist and execution
      *>   of the INVOKE statement is terminated." EC-OO-NULL is fatal (Table 13) and its checking is enabled by the
      *>   >>TURN directive (§2023:7.3.25), so the USE declarative runs and RESUME AT NEXT STATEMENT (§2023:14.9.33) continues
      *>   after each terminated INVOKE.
      *> Every expected line is DERIVED from the standard, not captured:
      *>   1 HANDLED=EC-OO-NULL  INVOKE NULL "PING": PING is never invoked (no PINGED), EC-OO-NULL is raised; the
      *>                         EXCEPTION-STATUS value is the exception-name, left-justified in its 31 positions.
      *>   2 AFTER1              RESUME AT NEXT STATEMENT.
      *>   3 HANDLED=EC-OO-NULL  INVOKE NULL with BY REFERENCE, keyword-less, BY CONTENT, BY VALUE and OMITTED
      *>                         arguments and a RETURNING item — the same EC-OO-NULL.
      *>   4 W=KEEP X=ABC        the statement was terminated, so GR8 never placed a result in W and no argument was
      *>                         passed: both keep their values.
      *>   5 EVALUATED           GR7 a): "Arithmetic-expression-1, boolean-expression-1, identifier-1, identifier-2,
      *>                         identifier-3, and identifier-5 are evaluated ... at the beginning of the execution
      *>                         of the INVOKE statement" - the inline invocation O :: "GETV" (identifier-3) runs
      *>                         before the null receiver's exception terminates the statement.
      *>   6 HANDLED=EC-OO-NULL  then GR5 raises EC-OO-NULL and no method is invoked.
      *>   7 AFTER2              RESUME AT NEXT STATEMENT.
      >>TURN EC-OO-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136NR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1136NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       01 N PIC 9(3) VALUE 5.
       01 W PIC X(4) VALUE "KEEP".
       01 O USAGE OBJECT REFERENCE PB1136NC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-NULL.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE NULL "PING".
           DISPLAY "AFTER1".
           INVOKE NULL "GETN" USING BY REFERENCE X X BY CONTENT N + 1 "LIT"
               BY VALUE N 7 BY REFERENCE OMITTED RETURNING W.
           DISPLAY "W=" W " X=" X.
           INVOKE PB1136NC "NEW" RETURNING O.
           INVOKE NULL "PING" USING BY CONTENT O :: "GETV".
           DISPLAY "AFTER2".
           STOP RUN.
       END PROGRAM PB1136NR.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1136NC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "PINGED".
       END METHOD PING.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           DISPLAY "EVALUATED".
           MOVE 7 TO R.
       END METHOD GETV.
       END OBJECT.
       END CLASS PB1136NC.
*>--- test
*> id: pb1137-invoke-by-reference-page-counter
*> rules: [SR-14.9.23.3-11]
*> portable: unverified
*>---
      *> kb/Work PB1137 - ISO 14.9.23.3 SR9: identifier-3 (a BY REFERENCE
      *> INVOKE argument) shall be an address-identifier or a data item
      *> defined in the file, working-storage, local-storage or linkage
      *> section. PAGE-COUNTER is a special register (8.4.3.15.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1137N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1137N1K.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb1137n1.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1137N1K.
       01 N4 PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD RPT.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 DC COLUMN 1 PIC 9(4) SOURCE N4.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1137N1K "NEW" RETURNING O.
           OPEN OUTPUT RPTF.
           INITIATE RPT.
           INVOKE O "TAKEPC" USING BY REFERENCE PAGE-COUNTER.
           TERMINATE RPT.
           CLOSE RPTF.
           STOP RUN.
       END PROGRAM PB1137N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1137N1K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEPC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP PIC 9(4).
       PROCEDURE DIVISION USING LP.
           MOVE 5 TO LP.
       END METHOD TAKEPC.
       END OBJECT.
       END CLASS PB1137N1K.
*>--- test
*> id: pb1137-invoke-returning-page-counter
*> rules: [SR-14.9.23.3-11]
*> portable: unverified
*>---
      *> kb/Work PB1137 - ISO 14.9.23.3 SR11: identifier-4 (the INVOKE
      *> RETURNING item) shall reference a data item defined in the file,
      *> working-storage, local-storage or linkage section; PAGE-COUNTER is
      *> a special register (8.4.3.15.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1137N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1137N2K.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb1137n2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1137N2K.
       01 N4 PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD RPT.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 DC COLUMN 1 PIC 9(4) SOURCE N4.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1137N2K "NEW" RETURNING O.
           OPEN OUTPUT RPTF.
           INITIATE RPT.
           INVOKE O "GETPC" RETURNING PAGE-COUNTER.
           TERMINATE RPT.
           CLOSE RPTF.
           STOP RUN.
       END PROGRAM PB1137N2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1137N2K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETPC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP PIC 9(4).
       PROCEDURE DIVISION RETURNING LP.
           MOVE 5 TO LP.
       END METHOD GETPC.
       END OBJECT.
       END CLASS PB1137N2K.
*>--- test
*> id: pb1137-invoke-bit-unaligned
*> rules: [SR-14.9.23.3-12]
*> portable: unverified
*>---
      *> kb/Work PB1137 - ISO 14.9.23.3 SR12: a bit data item passed BY
      *> REFERENCE shall be aligned on a byte boundary. B2 starts at bit 1
      *> of BG (8.5.1.6.3: bit items are assigned consecutively).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1137N3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1137N3K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1137N3K.
       01 BG.
          05 B1 PIC 1 USAGE BIT.
          05 B2 PIC 1(7) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1137N3K "NEW" RETURNING O.
           INVOKE O "TAKEB" USING B2.
           STOP RUN.
       END PROGRAM PB1137N3.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1137N3K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(7) USAGE BIT.
       PROCEDURE DIVISION USING LB.
           CONTINUE.
       END METHOD TAKEB.
       END OBJECT.
       END CLASS PB1137N3K.
*>--- test
*> id: pb5640-invoke-bit-refmod-data-length-2023
*> rules: [SR-14.9.23.3-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB5640. §2023:14.9.23.3 SR12: a bit identifier-3 or identifier-4 "shall be described such that it is aligned on a byte boundary and that
      *> subscripting and the leftmost position in a reference modification of that identifier consist of only fixed-point numeric literals or
      *> arithmetic expressions whose result is a positive integer" — the LENGTH is not constrained at 2023, so B8(1:L) with the data-name
      *> L is accepted (2002 and 2014 require the length to be a literal too: pb5640-invoke-bit-refmod-data-length). Why it can fail: the
      *> 2002/2014 whole-reference-modification rule is applied at 2023 and the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B8 PIC 1(16) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           IF O NOT = NULL
               INVOKE O "TAKEB" USING B8(1:L)
           END-IF.
           DISPLAY "COMPILED".
           GOBACK.
       END PROGRAM PB5640E.
*>--- test
*> id: pb1116-active-class-subordinate
*> rules: [SR-14.9.23.3-13]
*> portable: unverified
*>---
      *> kb/Work PB1116 - ISO 14.9.23.3 SR13: "If Identifier-3,
      *> identifier-4, or identifier-5 references a group item, there
      *> shall not be an item subordinate to that group item that is an
      *> object reference described with the ACTIVE-CLASS phrase." G is a
      *> strongly-typed group (the only legal home of a subordinate object
      *> reference, 13.18.60.3) whose TA is ACTIVE-CLASS, passed BY
      *> REFERENCE and BY CONTENT to TAKEG: COBOL2728 naming SR13 on
      *> each. (Before the fix both were refused only as the "Tier-C byte
      *> island" - a carrier limit, not the rule.)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1116A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS PB1116A.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 TA USAGE OBJECT REFERENCE ACTIVE-CLASS.
          05 TX PIC X(3).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G TYPE T.
       PROCEDURE DIVISION.
           INVOKE SELF "TAKEG" USING G
           INVOKE SELF "TAKEG" USING BY CONTENT G
           GOBACK.
       END METHOD RUNIT.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKEG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG TYPE T.
       PROCEDURE DIVISION USING LG.
           DISPLAY "LX=" TX OF LG
           GOBACK.
       END METHOD TAKEG.
       END OBJECT.
       END CLASS PB1116A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1116M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS PB1116A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1116A.
       PROCEDURE DIVISION.
           INVOKE PB1116A "NEW" RETURNING O
           INVOKE O "RUNIT"
           STOP RUN.
       END PROGRAM PB1116M.
*>--- test
*> id: message-tag-invoke-by-value
*> rules: [SR-14.9.23.3-15, SR-14.2.2-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-5 - 14.9.23.3 SR15: "If identifier-5 or its corresponding formal parameter is specified
      *> with the BY VALUE phrase, identifier-5 shall be of class message-tag, numeric, object or pointer." (cite.py --check
      *> 14.9.23.3 OK, SR 15.) 14.2.2 SR2 admits the same class as a BY VALUE formal (cite.py --check 14.2.2 OK, SR 2). The
      *> method TAKE declares a message-tag formal BY VALUE and the INVOKE passes a message tag BY VALUE: the formal is a
      *> detached copy (14.2.3 GR10), here the NULL content, so the callee sees NULL and its SET of the copy changes nothing
      *> for the caller.
      *> Derived: CALLEE NULL, then BACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTINVMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MTINVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE MTINVC.
       01 W-T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE MTINVC "NEW" RETURNING A.
           INVOKE A "TAKE" USING BY VALUE W-T.
           DISPLAY "BACK".
           GOBACK.
       END PROGRAM MTINVMAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. MTINVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION USING BY VALUE L-T.
       MAIN.
           IF L-T = NULL
              DISPLAY "CALLEE NULL"
           END-IF
           SET L-T TO NULL
           GOBACK.
       END METHOD TAKE.
       END OBJECT.
       END CLASS MTINVC.
