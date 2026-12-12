      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5676-invoke-parameterized-class
      *> rules: [GR-12.3.8.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5676. INVOKE of a parameterized class the REPOSITORY
      *> lists without EXPANDS: the name may be specified only in the
      *> REPOSITORY paragraph (§2023:12.3.8.4 GR1, §2014:12.3.7.3 GR1;
      *> at 2002 the determination D-PARAMETERIZED-UNEXPANDED).
      *> COBOL0823 states that ground, as COBOL0813 and COBOL0859 do,
      *> and cites the edition's rule.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB5676C INHERITS BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       END FACTORY.
       END CLASS PB5676C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5676P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB5676C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       M1.
           INVOKE PB5676C "NEW" RETURNING O.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PB5676P.
      *>--- test
      *> id: pb2103_prototype_refused_at_85
      *> rules: [GR-12.3.8.4-10]
      *> portable: unverified
      *>---
      *> kb/Work PB2103, PB4455. The program prototype (11.10.2 Format 2) and
      *> the REPOSITORY paragraph's program-specifier (12.3.8.2) are COBOL-
      *> 2002 introductions, so the caller of pb2103_program_of_85_through_
      *> prototype is refused at 85, with COBOL0900, before the compilation
      *> consults the external repository (no REPO-* diagnostic precedes
      *> it; DESIGN-external-repository 17.1): wiseowl/diagnostics/
      *> pb2103_prototype_refused_at_85.json.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2103R85 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       END PROGRAM P2103R85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2103R8M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P2103R85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9(4) VALUE 41.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL P2103R85 USING W-N
           STOP RUN.
       END PROGRAM P2103R8M.
      *>--- test
      *> id: pb2103_program_of_85_through_prototype
      *> rules: [GR-12.3.8.4-10, GR-8.3.2.2-L2.1]
      *> accept: [2002, 2014, 2023]
      *> files: [pb2103_legacy85.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb2103_legacy85.cbl > P2103L85", "{self}"]
      *>---
      *> kb/Work PB2103, PB4455 (DESIGN-external-repository 17.1, "an 85
      *> program called through a 2023 prototype"): the program called was
      *> compiled as COBOL-85 (wiseowl/options/<id>.pb2103_legacy85.cbl.json
      *> names the step's own edition, 85), and the program that calls it
      *> was compiled at the edition the test runs at, through a program
      *> prototype, a COBOL-2002 introduction (11.10.2 Format 2).
      *> 12.3.8.4 GR10 c): "the details are taken from the external
      *> repository for the program with the same name as the externalized
      *> name of the program prototype. That program is the one that will
      *> be called" (cite.py --check 12.3.8.4 -> OK 10) c)).
      *>
      *> DERIVATION. No program definition and no other prototype of the
      *> group is externalized P2103L85, so GR10 a) and b) do not apply and
      *> c) takes the program from the repository: the library compiled at
      *> 85. The prototype's USING formal PIC 9(4) matches the library's
      *> (13.7.3 SR2). The CALL passes W-N = 41 BY REFERENCE; the library
      *> displays it, adds 1 and returns by EXIT PROGRAM (GOBACK is not a
      *> COBOL-85 statement), so the caller sees W-N = 42.
      *> A repository entry carries no edition gate on its caller: the
      *> prototype is 2002 syntax and is refused at 85 before any REPO-*
      *> diagnostic could arise (the refusal pb2103_prototype_refused_at_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2103L85 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       END PROGRAM P2103L85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2103L8M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P2103L85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9(4) VALUE 41.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL P2103L85 USING W-N
           DISPLAY "W-N=" W-N
           STOP RUN.
       END PROGRAM P2103L8M.
      *>--- test
      *> id: pb2103_repo13_across_repository
      *> rules: [GR-12.3.8.4-11]
      *> accept: [2002, 2014, 2023]
      *> files: [pb2103_r13_fx.cbl, pb2103_r13_fg.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb2103_r13_fx.cbl > P2103RF", "pb2103_r13_fg.cbl > P2103RG", "{self}"]
      *>---
      *> kb/Work PB2103, PB4455 (DESIGN-external-repository 8.3 determination
      *> D-R3, 17.1): the externalized name selects the function even when
      *> the function that only the WORD names is also in the external
      *> repository. 12.3.8.4 GR11 c): "the details are taken from the
      *> external repository for the function with the same name as the
      *> externalized name of the function prototype. That function is the
      *> one that will be activated" (cite.py --check 12.3.8.4 -> OK 11)
      *> b), the paragraph that holds c)). NOTE 2: a specifier with no AS
      *> phrase has the function-prototype-name itself as its externalized
      *> name.
      *>
      *> DERIVATION. Two libraries are compiled apart, each into the
      *> directory every later step searches. P2103RFX AS "P2103RF"
      *> (user-function-name P2103RFX, externalized P2103RF, adds 200) is
      *> the assembly P2103RF.dll. P2103RF AS "P2103RG" (user-function-name
      *> P2103RF, externalized P2103RG, adds 100) is P2103RG.dll. 8.4.6.7: a
      *> user-function-name "may be referenced in the REPOSITORY paragraph
      *> of ... any subsequently-compiled source unit that specifies that
      *> user-function-name as a function-prototype-name", so the word
      *> P2103RF reaches the second library too. FUNCTION P2103RF has no AS
      *> phrase: its externalized name is P2103RF, GR11 c) takes the
      *> function of that name from the repository, P2103RFX: 1 + 200 =
      *> 201, and the standard does not rank the other clause (the word
      *> reaching P2103RG), so the externalized name wins as in
      *> GnuCOBOL 3.2.0, with warning COBOL2969 (REPO-13; pinned by
      *> ExternalRepositoryResolutionTests). FUNCTION P2103RH AS "P2103RG"
      *> has the externalized name P2103RG: the function P2103RF of the
      *> second library, 1 + 100 = 101.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2103RM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P2103RF
           FUNCTION P2103RH AS "P2103RG".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 1.
       01 WS-R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = FUNCTION P2103RF(WS-N).
           DISPLAY "F=" WS-R.
           COMPUTE WS-R = FUNCTION P2103RH(WS-N).
           DISPLAY "H=" WS-R.
           STOP RUN.
       END PROGRAM P2103RM.
      *>--- test
      *> id: pb2103_function_word_in_repository
      *> rules: [GR-12.3.8.4-11, DOC-A.1-67, GR-8.3.2.2-L2.1]
      *> accept: [2002, 2014, 2023]
      *> files: [pb2103_word_lib.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb2103_word_lib.cbl > P2103WG", "{self}"]
      *>---
      *> kb/Work PB2103, PB4455 (DESIGN-external-repository 8.3 determination
      *> D-R3 step 2, 17.1): the user-function-name of a function in the
      *> external repository reaches a later-compiled unit. 8.4.6.7: "A
      *> user-function-name may be referenced in the REPOSITORY paragraph
      *> of any source element that follows that function definition within
      *> the compilation group and, if the external repository is updated,
      *> in any subsequently-compiled source unit that specifies that
      *> user-function-name as a function-prototype-name in its REPOSITORY
      *> paragraph" (cite.py --check 8.4.6.7 -> OK).
      *>
      *> DERIVATION. The library function P2103WF AS "P2103WG" (user-
      *> function-name P2103WF, externalized P2103WG, adds 100) is compiled
      *> apart into the assembly P2103WG.dll, which the repository (the
      *> output directory, 9.3) publishes with the word P2103WF. This
      *> program's FUNCTION P2103WF has no AS phrase, so GR11's
      *> externalized name P2103WF names no function of the group or of the
      *> repository (NOTE 2); the specifier is legal all the same, because
      *> the word is the library function's user-function-name, so the
      *> details are the library function's and P2103WG is the function
      *> activated: 1 + 100 = 101, displayed in PIC 9(4) as 0101.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2103WM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P2103WF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 1.
       01 WS-R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = FUNCTION P2103WF(WS-N).
           DISPLAY "W=" WS-R.
           STOP RUN.
       END PROGRAM P2103WM.
      *>--- test
      *> id: pb2104_expansion_method_with_literal_argument
      *> rules: [GR-12.3.8.4-5, DOC-A.1-138]
      *> accept: [2002, 2014, 2023]
      *> files: [pb2104_skeleton_lib.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb2104_skeleton_lib.cbl > P2104SKL", "{self}"]
      *>---
      *> kb/Work PB2104 (DESIGN-external-repository 10.5). 9.3.12: "An
      *> expansion of a parameterized class is treated in all respects the
      *> same as if it were a class that is not a parameterized class."
      *> A class that is not parameterized, defined by another compilation
      *> group, accepts a numeric literal as the argument of one of its
      *> methods: with none of BY REFERENCE, BY CONTENT or BY VALUE written,
      *> the manner of passing is determined by general rule 6 of 14.9.23.4
      *> and the formal receives the literal's value. So HOLD-BOX, the expansion of
      *> P2104-Hold over P2104-Box that lives in an assembly of its own,
      *> does the same: INVOKE HB "SETN" USING 42 shows "N 042". The line
      *> fails to compile if the literal is crossed through the owner's
      *> internal profile, which is a member of the other assembly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2104LIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P2104-Box"
           CLASS HOLD AS "P2104-Hold"
           CLASS HOLD-BOX EXPANDS HOLD USING BOX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HB USAGE OBJECT REFERENCE HOLD-BOX.
       PROCEDURE DIVISION.
           INVOKE HOLD-BOX "NEW" RETURNING HB
           INVOKE HB "SETN" USING 42
           STOP RUN.
       END PROGRAM P2104LIT.
      *>--- test
      *> id: pb4650_unused_actual_expansion_is_one_class
      *> rules: [GR-12.3.8.4-5, DOC-A.1-138, DOC-A.1-201]
      *> accept: [2002, 2014, 2023]
      *> files: [pb4650_unused_actual_lib.cbl, pb4650_unused_actual_callee.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb4650_unused_actual_lib.cbl > P4650LIB", "pb4650_unused_actual_callee.cbl > P4650CAL", "{self}"]
      *>---
      *> kb/Work PB4650 (DESIGN-external-repository 10.5). 9.3.12: "Within a
      *> run unit, two classes with the same externalized object-class-name
      *> that are created by expanding the same parameterized class with the
      *> same actual parameters are the same class instance." This program and
      *> the program it calls (the build step P4650CAL) are two compilation
      *> groups; each expands COUNTER over BOX, and the formal ELEM is named by
      *> no member of COUNTER, so the code of the expansion holds no reference
      *> to BOX's assembly. There is still ONE class COUNTER-BOX, and its
      *> factory has ONE count: this program bumps it (N=001), the callee bumps
      *> the same count (N=002), this program bumps it again (N=003). Two
      *> classes would read N=001, N=001, N=002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4650ONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P4650-Box"
           CLASS COUNTER AS "P4650-Counter"
           CLASS COUNTER-BOX EXPANDS COUNTER USING BOX
           PROGRAM P4650CAL.
       PROCEDURE DIVISION.
           INVOKE COUNTER-BOX "BUMP"
           CALL P4650CAL
           INVOKE COUNTER-BOX "BUMP"
           STOP RUN.
       END PROGRAM P4650ONE.
      *>--- test
      *> id: pb2104_expansion_is_one_class_across_groups
      *> rules: [GR-12.3.8.4-5, DOC-A.1-138, DOC-A.1-201, GR-12.3.8.4-6]
      *> accept: [2002, 2014, 2023]
      *> files: [pb2104_skeleton_lib.cbl, pb2104_expansion_callee.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb2104_skeleton_lib.cbl > P2104SKL", "pb2104_expansion_callee.cbl > P2104CAL", "{self}"]
      *>---
      *> kb/Work PB2104 (DESIGN-external-repository 10.5, decision D3). 9.3.12:
      *> "Within a run unit, two classes with the same externalized object-
      *> class-name that are created by expanding the same parameterized
      *> class with the same actual parameters are the same class instance."
      *> This program and the program it calls (the build step P2104CAL) are
      *> two compilation groups; each writes the same expansion HOLD-BOX of
      *> P2104-Hold over P2104-Box. If each made a class of its own the
      *> two would be two CLR types and the object this program passes would
      *> not be an object of the class the callee's formal names. The group
      *> compiled second finds the first's expansion in the external
      *> repository (same name, same definition and actual, same key) and
      *> names that class, so one class exists and the callee's formal
      *> accepts the argument: the activation conforms (14.8.2.3.2 rule 3,
      *> "the same object-class-name"), EC-PROGRAM-ARG-MISMATCH sets no
      *> exception, and the callee's SHOW-IT shows the Box that was set to 7.
      *> Each line can fail: BOX 007 is missing if the callee did not
      *> receive the object (two classes), and 02 reads ARG MISMATCH if
      *> the activation did not conform.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2104ONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P2104-Box"
           CLASS HOLD AS "P2104-Hold"
           CLASS HOLD-BOX EXPANDS HOLD USING BOX
           PROGRAM P2104CAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B  USAGE OBJECT REFERENCE BOX.
       01 HB USAGE OBJECT REFERENCE HOLD-BOX.
       PROCEDURE DIVISION.
           INVOKE BOX "NEW" RETURNING B
           INVOKE B "SETV" USING 7
           INVOKE HOLD-BOX "NEW" RETURNING HB
           INVOKE HB "PUT" USING B
           CALL P2104CAL USING HB
               ON EXCEPTION DISPLAY "02 ARG MISMATCH"
               NOT ON EXCEPTION DISPLAY "02 CONFORMS"
           END-CALL
           STOP RUN.
       END PROGRAM P2104ONE.
      *>--- test
      *> id: pb4456_expansion_literals_at_every_column
      *> rules: [GR-6.5-8, SR-12.3.8.3-4, SR-12.3.8.3-6, GR-12.3.8.4-5, DOC-A.1-138]
      *> accept: [2002, 2014, 2023]
      *> files: [pb4456_literal_run_lib.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb4456_literal_run_lib.cbl > P4456LIB", "{self}"]
      *>---
      *> kb/Work PB4456 (DESIGN-external-repository 10.5). 6.4.2 "At least
      *> one alphanumeric character, national character, or hexadecimal
      *> digit of the literal content shall be specified on the continued
      *> line and on each continuation line", and "A pair of quotation
      *> symbols indicating a single quotation symbol within a literal
      *> shall be specified on the same line". 12.3.8.4 general rule 5:
      *> "The class object-class-name-1 is created from the parameterized
      *> class object-class-name-2 by replacing each specification of the
      *> formal parameter by the corresponding actual parameter." The
      *> parameterized class P4456-Hold (the build step) has a method that
      *> displays a long run of short literals (alphanumeric in both
      *> delimiters, with a doubled delimiter first, inside, last and
      *> alone, and hexadecimal) and then invokes the element. The
      *> expansion names only the external class P4456-Box, so it is
      *> compiled in an assembly of its own from its text, which is
      *> written as free-form lines of at most 200 positions: over the run
      *> a literal opens at every column of a line, including the last
      *> positions where its first content unit does not fit before the
      *> floating continuation indicator. SHOW-IT therefore shows each
      *> statement's literals joined, one line each, and then "BOX 042".
      *> Each line can fail: a literal read back wrong, the expansion text
      *> refused for a continued line with no content (COBOL2690), or the
      *> element not invoked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4456EXP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P4456-Box"
           CLASS HOLD AS "P4456-Hold"
           CLASS HOLD-BOX EXPANDS HOLD USING BOX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B  USAGE OBJECT REFERENCE BOX.
       01 HB USAGE OBJECT REFERENCE HOLD-BOX.
       PROCEDURE DIVISION.
           INVOKE BOX "NEW" RETURNING B
           INVOKE B "SETV" USING 42
           INVOKE HOLD-BOX "NEW" RETURNING HB
           INVOKE HB "PUT" USING B
           INVOKE HB "SHOW-IT"
           STOP RUN.
       END PROGRAM P4456EXP.
      *>--- test
      *> id: pb2104_expand_skeleton_refused_at_85
      *> rules: [SR-12.3.8.3-4, GR-12.3.8.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB2104. The class-specifier with its EXPANDS phrase (12.3.8.2)
      *> and the object reference to a class are COBOL-2002 introductions, so
      *> the program that expands a skeleton in pb2104_expand_skeleton_from_
      *> repository is refused below that edition: wiseowl/diagnostics/
      *> pb2104_expand_skeleton_refused_at_85.json.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2104E85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P2104-Box"
           CLASS HOLD AS "P2104-Hold"
           CLASS HOLD-BOX EXPANDS HOLD USING BOX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B  USAGE OBJECT REFERENCE BOX.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM P2104E85.
      *>--- test
      *> id: pb4456_expansion_literals_refused_at_85
      *> rules: [SR-12.3.8.3-4, GR-12.3.8.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB4456. The class-specifier with its EXPANDS phrase (12.3.8.2)
      *> and the object reference to a class are COBOL-2002 introductions, so
      *> the program that expands the skeleton of pb4456_expansion_literals_at_
      *> every_column is refused below that edition: wiseowl/diagnostics/
      *> pb4456_expansion_literals_refused_at_85.json.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4456E85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P4456-Box"
           CLASS HOLD AS "P4456-Hold"
           CLASS HOLD-BOX EXPANDS HOLD USING BOX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B  USAGE OBJECT REFERENCE BOX.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM P4456E85.
      *>--- test
      *> id: pb4650_unused_actual_expansion_refused_at_85
      *> rules: [SR-12.3.8.3-4, GR-12.3.8.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB4650. The class-specifier with its EXPANDS phrase (12.3.8.2)
      *> is a COBOL-2002 introduction, so the program that expands COUNTER in
      *> pb4650_unused_actual_expansion_is_one_class is refused below that
      *> edition: wiseowl/diagnostics/pb4650_unused_actual_expansion_refused_at_85.json.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4650E85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P4650-Box"
           CLASS COUNTER AS "P4650-Counter"
           CLASS COUNTER-BOX EXPANDS COUNTER USING BOX.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM P4650E85.
