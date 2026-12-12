*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1744-interface-parameter-name-intrinsic
*> rules: [SR-12.3.8.3-12]
*> portable: unverified
*>---
      *> kb/Work PB1744 - ISO 12.3.8.3 SR12 (cite.py OK): "Intrinsic-function-name-1
      *> shall not be specified as a user-defined word within the scope of this
      *> REPOSITORY paragraph." The parameterized INTERFACE's parameter-name MOD is
      *> the intrinsic-function-name its own REPOSITORY identifies.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1744IPN USING MOD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE MOD
           FUNCTION MOD INTRINSIC.
       PROCEDURE DIVISION.
       END INTERFACE PB1744IPN.
*>--- test
*> id: pb1083-all-intrinsic-2023-names
*> rules: [SR-12.3.8.3-13]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:12.3.8.3 SR13 with Annex E.2 item 13 (kb/Work
      *> PB1083): under FUNCTION ALL INTRINSIC the COBOL-2023 function
      *> names CONCAT, FIND-STRING and BASECONVERT "are prohibited within
      *> the scope of that REPOSITORY paragraph as user-defined words".
      *> At COBOL-2014 the same program compiles
      *> (2014/pb1083_all_intrinsic_edition_names). COBOL1649.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083E3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CONCAT PIC 9 VALUE 1.
       01 FIND-STRING PIC 9 VALUE 2.
       01 BASECONVERT PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           DISPLAY CONCAT FIND-STRING BASECONVERT
           STOP RUN.
*>--- test
*> id: pb1744-parameter-name-intrinsic
*> rules: [SR-12.3.8.3-13]
*> portable: unverified
*>---
      *> kb/Work PB1744 - ISO 12.3.8.3 SR13 (cite.py OK): "If ALL is specified in
      *> the intrinsic format of the function-specifier, none of the names of the
      *> intrinsic functions may be specified as a user-defined word within the
      *> scope of this REPOSITORY paragraph." A parameter-name is a user-defined
      *> word (8.3.2.2), and SQRT is an intrinsic-function-name.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1744PN INHERITS FROM BASE USING SQRT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS SQRT
           FUNCTION ALL INTRINSIC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1744PN.
*>--- test
*> id: pb1744_parameter_name_all_intrinsic
*> rules: [SR-12.3.8.3-13]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1744 - ISO 12.3.8.3 SR13 (cite.py OK) prohibits only "the names of
      *> the intrinsic functions" as user-defined words in the scope of a REPOSITORY
      *> paragraph that specifies FUNCTION ALL INTRINSIC. The parameter-name ELT is
      *> no intrinsic-function-name, so this parameterized class is legal; its
      *> expansion PB1744W-TXT (12.3.8.4 GR5) runs a method that writes UPPER-CASE
      *> without the FUNCTION keyword, which the ALL INTRINSIC specifier admits.
      *> Expected: TXT / ABC.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1744TXT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "TXT".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1744TXT.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1744W INHERITS FROM BASE USING ELT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS ELT
           FUNCTION ALL INTRINSIC.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM USAGE OBJECT REFERENCE ELT.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE ELT.
       PROCEDURE DIVISION USING X.
           SET ITEM TO X.
       END METHOD PUT.
       METHOD-ID. SHOW-IT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X(3).
       PROCEDURE DIVISION.
           INVOKE ITEM "SHOW".
           MOVE UPPER-CASE("abc") TO W.
           DISPLAY W.
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS PB1744W.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1744M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1744TXT
           CLASS PB1744W
           CLASS PB1744W-TXT EXPANDS PB1744W USING PB1744TXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE PB1744TXT.
       01 H USAGE OBJECT REFERENCE PB1744W-TXT.
       PROCEDURE DIVISION.
           INVOKE PB1744TXT "NEW" RETURNING T.
           INVOKE PB1744W-TXT "NEW" RETURNING H.
           INVOKE H "PUT" USING T.
           INVOKE H "SHOW-IT".
           GOBACK.
       END PROGRAM PB1744M.
*>--- test
*> id: pb1083-cobol-words-synonym-as-user-word
*> rules: [SR-12.3.8.3-13, GR-12.3.8.4-14]
*> portable: unverified
*>---
       >>COBOL-WORDS EQUATE "PI" WITH "MYPI"
       >>COBOL-WORDS SUBSTITUTE "E" BY "EULER"
      *> ISO/IEC 1989:2023 §2023:12.3.8.4 GR14 (kb/Work PB1083): under
      *> FUNCTION ALL INTRINSIC an EQUATE literal-2 is ADDED to the list of
      *> intrinsic function names and a SUBSTITUTE literal-5 REPLACES its
      *> literal-4 there, so MYPI and EULER are intrinsic-function-names
      *> the REPOSITORY identifies and §2023:12.3.8.3 SR13 forbids them as
      *> data-names. They used to compile, the data item shadowing the
      *> function. COBOL1649.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083SY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MYPI PIC 9 VALUE 7.
       01 EULER PIC 9 VALUE 8.
       PROCEDURE DIVISION.
           DISPLAY MYPI EULER
           STOP RUN.
*>--- test
*> id: l1c24_repository_self_program_specifier
*> rules: [SR-12.3.8.3-15]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:12.3.8.3 SR15 — a program-specifier naming its own or a
      *> containing program definition is ignored
      *> RULE §2023:12.3.8.3 SR15: "If the specified program-prototype-name-1
      *>   is the name of the program definition in which this
      *>   REPOSITORY paragraph is specified or the name of a containing
      *>   program definition, references to program-prototype-name-1
      *>   are to the named program definition and this
      *>   program-specifier is ignored."
      *>   cite.py --check 12.3.8.3 "If the specified program-prototype-
      *>   name-1 is the name of the program definition in which this
      *>   REPOSITORY paragraph is specified or the name of a containing
      *>   program definition" -> OK §2023:12.3.8.3 SR15
      *>   cite.py --check 12.3.8.4 "Program-prototype-name-1 is the
      *>   name of a program prototype that may be used throughout the
      *>   scope of the containing environment division"
      *>     -> OK §2023:12.3.8.4 GR10
      *> SET-UP: L1C24R (RECURSIVE, outermost) writes PROGRAM L1C24R AS
      *>   "L1C24T" and, as a control, PROGRAM L1C24U AS "L1C24T".
      *>   L1C24T is a real program printing OTHER-T. L1C24S is directly
      *>   contained in L1C24R and inherits its REPOSITORY (GR10 scope).
      *>   L1C24V counts activations of L1C24R in its WORKING-STORAGE
      *>   and returns the count into L1C24R's LOCAL-STORAGE MY-DEPTH.
      *>   (L1C24R itself declares no WORKING-STORAGE: a RECURSIVE
      *>   program with contained programs AND working-storage is a
      *>   documented recognized-not-implemented shape, COBOL0899
      *>   recursive-contained-working-storage, unrelated to SR15.)
      *> EXPECTED OUTPUT, DERIVED:
      *>   SELF-R DEPTH=1  the run unit starts in L1C24R.
      *>   OTHER-T         control: L1C24U is not self-named, so CALL
      *>                   L1C24U reaches the program known as L1C24T.
      *>   SELF-R DEPTH=2  CALL L1C24R inside L1C24R: the self-named
      *>                   specifier is ignored (SR15 own-definition
      *>                   arm);
      *>                   L1C24R recurses (RECURSIVE) - not OTHER-T.
      *>   SELF-R DEPTH=3  CALL "L1C24S" enters the contained program,
      *>                   whose CALL L1C24R names a CONTAINING program
      *>                   definition (SR15 containing arm): L1C24R
      *>                   again.
      *>   END-R           after the calls return to depth 1.
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24T IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM L1C24T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24R RECURSIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM L1C24R AS "L1C24T"
           PROGRAM L1C24U AS "L1C24T".
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 MY-DEPTH PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "L1C24V" USING MY-DEPTH.
           DISPLAY "SELF-R DEPTH=" MY-DEPTH.
           IF MY-DEPTH = 1
               CALL L1C24U
               CALL L1C24R
               CALL "L1C24S"
               DISPLAY "END-R"
           END-IF.
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24S.
       PROCEDURE DIVISION.
       S-P.
           CALL L1C24R.
           GOBACK.
       END PROGRAM L1C24S.
       END PROGRAM L1C24R.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24T.
       PROCEDURE DIVISION.
       T-P.
           DISPLAY "OTHER-T".
           GOBACK.
       END PROGRAM L1C24T.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ACTIVATIONS PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 LK-DEPTH PIC 9.
       PROCEDURE DIVISION USING LK-DEPTH.
       V-P.
           ADD 1 TO ACTIVATIONS.
           MOVE ACTIVATIONS TO LK-DEPTH.
           GOBACK.
       END PROGRAM L1C24V.
*>--- test
*> id: pb237-repository-program-literal-class
*> rules: [SR-12.3.8.3-2]
*> portable: unverified
*>---
      *> ISO 1989:2023 12.3.8.3 syntax rule 2: "Literal-1, literal-2, literal-3,
      *> literal-4, and literal-5 shall be alphanumeric literals or national literals
      *> and shall be neither figurative constants nor zero-length literals."
      *> literal-3 here is a FIGURATIVE CONSTANT, which the rule names outright.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237NLIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SOME-PROTO AS ZERO.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb4822-function-literal5-refused-reference
*> rules: [SR-12.3.8.3-2, FMT-12.3.8.2, DOC-A.1-163]
*> portable: unverified
*>---
      *> ISO 12.3.8.3 SR2: literal-5 shall not be a zero-length literal. The refusal is reported where the
      *> specifier is written; the reference to the function below is its cascade and draws no second
      *> diagnostic of its own (kb/Work PB4822). Below 2002 there is no REPOSITORY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4822NEG1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION MYF AS "".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION MYF(1)
           STOP RUN.
*>--- test
*> id: pb974-repository-class-as-zero-length
*> rules: [SR-12.3.8.3-2, FMT-12.3.8.2, DOC-A.1-163]
*> portable: unverified
*>---
      *> ISO 12.3.8.3 SR2: "Literal-1, literal-2, literal-3, literal-4, and literal-5 shall be alphanumeric
      *> literals or national literals and shall be neither figurative constants nor zero-length literals."
      *> The class-specifier's `AS literal-1` (12.3.8.2) is therefore refused when zero-length - unlike the
      *> CLASS-ID paragraph's own AS literal, whose 11.3.3 SR1 omits the zero-length exclusion (kb/Work PB974:
      *> the phrase did not parse at all on this specifier before). Below 2002 there is no REPOSITORY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB974NEG1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOXY AS "".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
