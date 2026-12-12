      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2_use_ec_synonym
      *> rules: [2002-SR-14.8.45.2-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.45.2 SR12 - "EC is synonymous with EXCEPTION
      *>   CONDITION." D1 is written USE AFTER EC, D2 USE AFTER EXCEPTION
      *>   CONDITION; both are format 3 and select their own condition.
      *> Flow: COMPUTE Q = 5 * 9 into PIC S9 with no SIZE ERROR phrase
      *>   sets EC-SIZE-TRUNCATION; COMPUTE Q = 5 / N with N = 0 sets
      *>   EC-SIZE-ZERO-DIVIDE (§2002:14.6.4). Checking is on, so each runs
      *>   the declarative naming it (§2002:14.5.12.1.2 GR2), whose
      *>   FUNCTION EXCEPTION-STATUS is the 31-character, left-justified
      *>   exception-name (§2002:15.28.2 RV1). RESUME AT NEXT STATEMENT
      *>   continues after the interrupted COMPUTE (§2002:14.8.31.3 GR2).
      *> Each leg can fail: a refusal of either spelling fails the
      *>   compile; a spelling that bound differently (or not at all)
      *>   loses its line or selects the wrong declarative.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USE02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 Q PIC S9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EC EC-SIZE-TRUNCATION.
       D1-P.
           DISPLAY "EC-FORM [" FUNCTION EXCEPTION-STATUS "]"
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D2-P.
           DISPLAY "LONG-FORM [" FUNCTION EXCEPTION-STATUS "]"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M1.
           COMPUTE Q = 5 * 9
           DISPLAY "AFTER-1"
           COMPUTE Q = 5 / N
           DISPLAY "AFTER-2"
           GOBACK.
       END PROGRAM G2USE02.
      *>--- test
      *> id: g2_use_file_phrase_ec_i_o
      *> rules: [2002-SR-14.8.45.2-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.45.2 SR13 - "Exception-name-2 shall be an
      *>   exception-name beginning with 'EC-I-O'." The legal form: the
      *>   FILE phrase follows EC-I-O (level 2) and EC-I-O-PERMANENT-ERROR
      *>   (level 3), each beginning with 'EC-I-O'; the program compiles
      *>   and runs. Its refused twin g2_use_file_phrase_not_ec_i_o writes
      *>   FILE after EC-SIZE.
      *> Each leg can fail: a FILE phrase refused after an EC-I-O name
      *>   fails the compile.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USE03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2use03.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EC EC-I-O FILE F1.
       D1-P.
           DISPLAY "D1".
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-PERMANENT-ERROR
               FILE F1.
       D2-P.
           DISPLAY "D2".
       END DECLARATIVES.
       M SECTION.
       M1.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM G2USE03.
      *>--- test
      *> id: g2_use_file_phrase_not_ec_i_o
      *> rules: [2002-SR-14.8.45.2-13]
      *> portable: unverified
      *>---
      *> §2002:14.8.45.2 SR13 - "Exception-name-2 shall be an
      *>   exception-name beginning with 'EC-I-O'." The FILE phrase here
      *>   follows EC-SIZE, which does not begin with 'EC-I-O': the
      *>   source violates the rule and is refused. Expected: COBOL0715.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USE03N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2use03n.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EC EC-SIZE FILE F1.
       D1-P.
           DISPLAY "D1".
       END DECLARATIVES.
       M SECTION.
       M1.
           DISPLAY "OK"
           STOP RUN.
      *>--- test
      *> id: g2use01-eo-interface-in-repository
      *> rules: [2002-SR-14.8.45.2-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.45.2 SR17 - "Interface-name-1 shall be the name of an
      *>   interface specified in the REPOSITORY paragraph." G2IF01 is a
      *>   non-parameterized interface specified in G2USE04's REPOSITORY,
      *>   so both USE AFTER EXCEPTION OBJECT G2IF01 and its synonym
      *>   USE AFTER EO G2IF01 (§2002:14.8.45.2 SR15) are ACCEPTED, one in
      *>   each of the two programs below.
      *> That the name means the interface is shown by running it:
      *>   G2CL01 is described with IMPLEMENTS G2IF01, so a RAISE of an
      *>   instance of it selects the declarative (§2002:14.8.45.3 GR13b:
      *>   "is described with an IMPLEMENTS clause that references
      *>   interface-name-1, the associated declarative is executed") and,
      *>   once it completes, execution continues after the RAISE
      *>   (§2002:14.5.12.1.4). Expected: IFACE-1, AFTER-1, IFACE-2,
      *>   AFTER-2. A compiler that refused the interface name fails to
      *>   compile; one that resolved it to anything else does not run the
      *>   declarative.
      *> Refused beside it (not the closing witness): an interface defined
      *>   in the compilation group but not specified in the REPOSITORY
      *>   paragraph, g2use02-eo-interface-not-in-repository. The
      *>   unexpanded parameterized interface is WiseOwl's recorded
      *>   determination (kb/Work PB5625 reading A), not this case's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USE04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2CL01
           INTERFACE G2IF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OX              USAGE OBJECT REFERENCE G2CL01.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IF-SEC SECTION.
           USE AFTER EXCEPTION OBJECT G2IF01.
       IF-P.
           DISPLAY "IFACE-1".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE G2CL01 "NEW" RETURNING OX
           RAISE OX
           DISPLAY "AFTER-1"
           CALL "G2USE01B"
           GOBACK.
       END PROGRAM G2USE04.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USE01B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2CL01
           INTERFACE G2IF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OY              USAGE OBJECT REFERENCE G2CL01.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EO-SEC SECTION.
           USE AFTER EO G2IF01.
       EO-P.
           DISPLAY "IFACE-2".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE G2CL01 "NEW" RETURNING OY
           RAISE OY
           DISPLAY "AFTER-2"
           GOBACK.
       END PROGRAM G2USE01B.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2IF01.
       END INTERFACE G2IF01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2CL01 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE G2IF01.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS G2IF01.
       END OBJECT.
       END CLASS G2CL01.
      *>--- test
      *> id: g2use02-eo-interface-not-in-repository
      *> rules: [2002-SR-14.8.45.2-17]
      *> portable: unverified
      *>---
      *> §2002:14.8.45.2 SR17 - "Interface-name-1 shall be the name of an
      *>   interface specified in the REPOSITORY paragraph." G2IF02 is an
      *>   interface of this compilation group, but G2USE05's REPOSITORY
      *>   paragraph specifies only CLASS BASE, so the declarative section
      *>   at line 22 (its USE statement) is refused. This refusal stands
      *>   beside the accepted case g2use01-eo-interface-in-repository; it
      *>   is not the closing witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USE05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EO-SEC SECTION.
           USE AFTER EXCEPTION OBJECT G2IF02.
       EO-P.
           DISPLAY "HANDLER".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           STOP RUN.
       END PROGRAM G2USE05.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2IF02.
       END INTERFACE G2IF02.
      *>--- test
      *> id: g2_use_declarative_references
      *> rules: [2002-SR-14.8.45.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.45.2 SR3 - "Within a declarative procedure, there
      *>   shall be no reference to any nondeclarative procedures except
      *>   in a RESUME statement." The legal forms: the declarative
      *>   references declarative procedures only (PERFORM D1-NOTE,
      *>   GO TO D1-END) and reaches the nondeclarative ND-P only through
      *>   RESUME AT ND-P, the exemption the rule grants. WiseOwl warns
      *>   (COBOL2375) on the violating form, a PERFORM or GO TO of a
      *>   nondeclarative procedure (docs/CONFORMANCE.md D-DECLREF); this
      *>   program draws no such warning.
      *> Flow: COMPUTE Q = 5 / N with N = 0 and no SIZE ERROR phrase sets
      *>   EC-SIZE-ZERO-DIVIDE (§2002:14.6.4) and, checking being on, runs
      *>   the declarative (§2002:14.5.12.1.2 GR2). RESUME AT ND-P
      *>   transfers "as if a GO TO procedure-name-1 were executed"
      *>   (§2002:14.8.31.3 GR3), so AFTER-COMPUTE is never displayed.
      *> Each leg can fail: a refusal of the RESUME exemption or of the
      *>   in-declarative PERFORM/GO TO fails the compile; a RESUME that
      *>   returned to the next statement shows AFTER-COMPUTE; a GO TO
      *>   that fell through shows D1-NOTE twice.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USE01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 Q PIC S9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D1-P.
           DISPLAY "D1 ENTERED"
           PERFORM D1-NOTE
           GO TO D1-END.
       D1-NOTE.
           DISPLAY "D1-NOTE".
       D1-END.
           RESUME AT ND-P.
       END DECLARATIVES.
       M SECTION.
       M1.
           DISPLAY "START"
           COMPUTE Q = 5 / N
           DISPLAY "AFTER-COMPUTE"
           GOBACK.
       ND-P.
           DISPLAY "ND-P"
           GOBACK.
       END PROGRAM G2USE01.
