      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb2104_expand_skeleton_from_repository
      *> rules: [SR-12.3.8.3-4, SR-12.3.8.3-6, GR-12.3.8.4-5, DOC-A.1-138, DOC-A.1-161]
      *> accept: [2002, 2014, 2023]
      *> files: [pb2104_skeleton_lib.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb2104_skeleton_lib.cbl > P2104SKL", "{self}"]
      *>---
      *> kb/Work PB2104 (DESIGN-external-repository 10.5). 9.3.12: "An
      *> expansion of a parameterized class is treated in all respects the
      *> same as if it were a class that is not a parameterized class."
      *> 12.3.8.4 general rule 5: "The class object-class-name-1 is
      *> created from the parameterized class object-class-name-2 by
      *> replacing each specification of the formal parameter by the
      *> corresponding actual parameter." The parameterized class
      *> P2104-Hold and the class P2104-Box are defined by another
      *> compilation group (the build step): this program names them in
      *> its REPOSITORY (12.3.8.3 syntax rule 6 b: information in the
      *> external repository for each) and expands the one over the
      *> other. HOLD-BOX is therefore P2104-Hold with ELEM read as
      *> P2104-Box: PUT stores the Box it is given and SHOW-IT invokes
      *> the Box's SHOW, which shows the number the Box was set to, so
      *> "BOX 042". Each line can fail: the skeleton cannot be found,
      *> the expansion cannot be made from its recorded text, or the
      *> expansion does not name the Box the actual names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2104EXP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P2104-Box"
           CLASS HOLD AS "P2104-Hold"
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
       END PROGRAM P2104EXP.
      *>--- test
      *> id: pb7011_skeleton_define_refused_at_85
      *> rules: [SR-12.3.8.3-6, GR-12.3.8.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB7011. The compiler directive DEFINE, the constant
      *> entry and the class-specifier with its EXPANDS phrase are
      *> COBOL-2002 introductions, so the program of
      *> pb7011_skeleton_reads_its_definitions_define is refused below
      *> that edition: wiseowl/diagnostics/
      *> pb7011_skeleton_define_refused_at_85.json.
       >>DEFINE XV AS 9
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7011E85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P7011-Box"
           CLASS HOLD AS "P7011-Hold"
           CLASS HOLD-BOX EXPANDS HOLD USING BOX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HB USAGE OBJECT REFERENCE HOLD-BOX.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM P7011E85.
      *>--- test
      *> id: pb7011_skeleton_reads_its_definitions_define
      *> rules: [SR-12.3.8.3-6, GR-12.3.8.4-5, SR-13.10.3-8]
      *> accept: [2002, 2014, 2023]
      *> files: [pb7011_define_lib.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb7011_define_lib.cbl > P7011LIB", "{self}"]
      *>---
      *> kb/Work PB7011. 7.3.11.4 general rule 1: in text that follows a
      *> DEFINE directive, the compilation variable may be used in a
      *> constant entry where the FROM phrase is specified. The constant
      *> entry K of the parameterized class P7011-Hold is text of the
      *> library group, whose DEFINE gave XV the value 5; this group
      *> expands that class, and defines XV as 9 itself, which does not
      *> reach the library's text. K is therefore 5: "K 5".
       >>DEFINE XV AS 9
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7011EXP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P7011-Box"
           CLASS HOLD AS "P7011-Hold"
           CLASS HOLD-BOX EXPANDS HOLD USING BOX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HB USAGE OBJECT REFERENCE HOLD-BOX.
       PROCEDURE DIVISION.
           INVOKE HOLD-BOX "NEW" RETURNING HB
           INVOKE HB "SHOW-IT"
           STOP RUN.
       END PROGRAM P7011EXP.
      *>--- test
      *> id: pb2104_import_class_refused_at_85
      *> rules: [SR-12.3.8.3-6, GR-12.3.8.4-6]
      *> portable: unverified
      *>---
      *> kb/Work PB2104. The class-specifier and the object reference to
      *> a class another group defines are COBOL-2002 introductions
      *> (12.3.8.2 class-specifier; 13.18.60 USAGE OBJECT REFERENCE),
      *> so the program that imports a class in pb2104_import_class_under_
      *> another_word is refused below that edition: wiseowl/
      *> diagnostics/pb2104_import_class_refused_at_85.json.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2104R85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACCT AS "P2104-Ledger".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A OBJECT REFERENCE ACCT.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM P2104R85.
      *>--- test
      *> id: pb2104_import_class_under_another_word
      *> rules: [SR-12.3.8.3-6, GR-12.3.8.4-6, DOC-A.1-161, GR-8.3.2.2-L2.1]
      *> accept: [2002, 2014, 2023]
      *> files: [pb2104_ledger_lib.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb2104_ledger_lib.cbl > P2104LIB", "{self}"]
      *>---
      *> kb/Work PB2104 (DESIGN-external-repository 8.4, 10.1; docs/
      *> CONFORMANCE.md DOC-A.1-161). 12.3.8.3 syntax rule 6: "b) If
      *> literal-1 is not specified, there shall be information in the
      *> external repository for the class object-class-name-1", and
      *> "a) If literal-1 is specified, there shall be information in
      *> the external repository for the class literal-1". 12.3.8.4
      *> general rule 6: "The compiler shall use the information
      *> specified for object-class-name-1 together with the external
      *> repository to determine the details of the class that is to
      *> be used." The class P2104-Ledger is defined by another
      *> compilation group (the build step) and this program names it
      *> by ANOTHER word, ACCT, through AS "P2104-Ledger": the
      *> repository holds the class under its externalized name, so
      *> the class is found, its methods are invoked and its objects
      *> are passed to the other group's program P2104SB, whose
      *> formal is an OBJECT REFERENCE of "the same object-class-name"
      *> (14.8.2.3.2 rule 3): the class is one class whatever word
      *> each group gives it, so the activation conforms and the
      *> EC-PROGRAM-ARG-MISMATCH check at the CALL (14.9.4.4 GR3 d))
      *> sets no exception. The word ACCT is this program's alone, so
      *> a run-time description that spelled it would differ from
      *> P2104SB's LEDGER spelling; the description carries the
      *> externalized name. Each line can fail: 01 if the import,
      *> the NEW factory method or an imported method's argument
      *> crossing is wrong, 02 if the descriptions differ.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2104IM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACCT AS "P2104-Ledger"
           PROGRAM P2104SB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A OBJECT REFERENCE ACCT.
       01 AMT PIC 9(4) VALUE 25.
       01 B PIC 9(4).
       PROCEDURE DIVISION.
           INVOKE ACCT "New" RETURNING A
           INVOKE A "DEPOSIT" USING AMT
           INVOKE A "DEPOSIT" USING AMT
           INVOKE A "BALANCE" RETURNING B
           DISPLAY "01 BALANCE " B
           CALL P2104SB USING A
               ON EXCEPTION DISPLAY "02 ARG MISMATCH"
               NOT ON EXCEPTION DISPLAY "02 CONFORMS"
           END-CALL
           STOP RUN.
       END PROGRAM P2104IM.
      *>--- test
      *> id: pb2104_import_interface_and_property
      *> rules: [SR-12.3.8.3-9, GR-12.3.8.4-9, SR-12.3.8.3-16, DOC-A.1-162, GR-11.6.4-1, GR-8.3.2.2-L2.1]
      *> accept: [2002, 2014, 2023]
      *> files: [pb2104_speaker_lib.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb2104_speaker_lib.cbl > P2104SPK", "{self}"]
      *>---
      *> kb/Work PB2104 (DESIGN-external-repository 8.4, 8.5, 10.6).
      *> 12.3.8.3 syntax rule 9: "there shall be information in the
      *> external repository for the interface" a specifier names
      *> (the same rule 6 states for a class), and syntax rule 16: a
      *> PROPERTY specifier needs "information in the external
      *> repository for the property ... that is part of one of the
      *> classes or interfaces that are declared in this REPOSITORY
      *> paragraph". The interface P2104-Speaker, the class
      *> P2104-Dog that implements it and the class P2104-Acct with a
      *> property BAL are defined by another compilation group (the
      *> build step); this program names them by other words, SP, DOG
      *> and ACCT, through AS. A reference of the imported interface
      *> holds an object of the imported class (11.8.4 general rule
      *> 1: an object implements the interfaces its class does) and
      *> of a class this program defines itself that implements the
      *> imported interface (11.8.3 syntax rule 1); the property is
      *> set and got through the imported class's accessors (8.4.3.9).
      *> Each line can fail: 01 and 02 if the interface or the class is
      *> not found, or the method crosses wrongly, 03 if the property's
      *> accessors are not the imported class's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2104IFP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DOG AS "P2104-Dog"
           CLASS ACCT AS "P2104-Acct"
           CLASS P2104CAT
           INTERFACE SP AS "P2104-Speaker"
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S OBJECT REFERENCE SP.
       01 A OBJECT REFERENCE ACCT.
       01 R PIC X(5).
       01 W PIC 9(5).
       PROCEDURE DIVISION.
           INVOKE DOG "New" RETURNING S
           INVOKE S "SPEAK" RETURNING R
           DISPLAY "01 IMPORTED " R
           INVOKE P2104CAT "New" RETURNING S
           INVOKE S "SPEAK" RETURNING R
           DISPLAY "02 OWN      " R
           INVOKE ACCT "New" RETURNING A
           MOVE 7 TO BAL OF A
           MOVE BAL OF A TO W
           DISPLAY "03 PROPERTY " W
           STOP RUN.
       END PROGRAM P2104IFP.

       IDENTIFICATION DIVISION.
       CLASS-ID. P2104CAT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE SP AS "P2104-Speaker".
       OBJECT. IMPLEMENTS SP.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OUT-TEXT PIC X(5).
       PROCEDURE DIVISION RETURNING OUT-TEXT.
           MOVE "MEOW" TO OUT-TEXT.
       END METHOD SPEAK.
       END OBJECT.
       END CLASS P2104CAT.
      *>--- test
      *> id: pb2104_import_interface_refused_at_85
      *> rules: [SR-12.3.8.3-9, SR-12.3.8.3-16]
      *> portable: unverified
      *>---
      *> kb/Work PB2104. The interface-specifier and the property-specifier
      *> are COBOL-2002 introductions (12.3.8.2), so the program that
      *> imports an interface and a property in pb2104_import_interface_
      *> and_property is refused below that edition: wiseowl/diagnostics/
      *> pb2104_import_interface_refused_at_85.json.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2104I85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE SP AS "P2104-Speaker"
           PROPERTY BAL.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM P2104I85.
      *>--- test
      *> id: pb2103_prototype_group_split_across_units
      *> rules: [SR-13.7.3-2, GR-12.3.8.4-10, DOC-A.1-66, GR-10.6.3-1, SR-12.3.8.3-14]
      *> accept: [2002, 2014, 2023]
      *> files: [pb2103_split_def.cbl]
      *> portable: unverified
      *> main: yes
      *> build: ["pb2103_split_def.cbl > P2103SQ", "{self}"]
      *>---
      *> kb/Work PB1115, PB2103, PB4455 (DESIGN-external-repository 17.1,
      *> "the pb1115 shape split across two units"): the program prototype
      *> and the program definition are in different compilation groups, so
      *> the match 13.7.3 SR2 asks of their descriptions is made through
      *> the external repository. 13.7.3 SR2: "The description of the
      *> formal parameters and the returning item that appear in the
      *> linkage section of a function prototype or a program prototype
      *> shall match the description of the formal parameters and the
      *> returning item in the corresponding function definition or program
      *> definition" (cite.py --check 13.7.3 -> OK 2)). What a description
      *> is, for that match, is 8.5.3.1's: "The essential characteristics
      *> of a type, which is identified by its type-name, are the relative
      *> positions and lengths of the elementary items defined in the type
      *> declaration, and the ALIGNED, BLANK WHEN ZERO, DYNAMIC LENGTH,
      *> JUSTIFIED, PICTURE, SIGN, SYNCHRONIZED, and USAGE clauses
      *> specified for each of these elementary items" (cite.py --check
      *> 8.5.3.1 -> OK); intermediate grouping and the data-names are not
      *> among them.
      *>
      *> DERIVATION. The prototype P2103SQ declares 01 L-G (05 PIC 9(2),
      *> 05 PIC X(2)). The definition P2103SDEF AS "P2103SQ", compiled
      *> apart (the build step), declares 01 D-G whose intermediate group
      *> D-S holds the PIC 9(2) and whose PIC X(2) follows it: the same
      *> elementary layout under other names and another grouping. The
      *> descriptions match, so the compilation against the repository
      *> entry succeeds with no warning that the prototype differs from the
      *> published one (--repository-check, REPO-9; pinned by
      *> ExternalRepositoryResolutionTests), and, with
      *> EC-PROGRAM-ARG-MISMATCH checking on in both units
      *> (14.9.4.4 GR3 d)), the activation finds the argument conforming
      *> to the formal, so ON EXCEPTION does not execute. 12.3.8.4 GR10 b):
      *> the details are the prototype's and the program called is the one
      *> with its externalized name, P2103SQ, the library. The library
      *> displays its view of the group, A=07 B=XY, adds 5 to D-A and moves
      *> "ZZ" to D-B; BY REFERENCE shares the storage, so the caller sees
      *> W-A=12 W-B=ZZ.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2103SQ IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-G.
          05 L-A PIC 9(2).
          05 L-B PIC X(2).
       PROCEDURE DIVISION USING L-G.
       END PROGRAM P2103SQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2103SM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P2103SQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-G.
          05 W-A PIC 9(2) VALUE 7.
          05 W-B PIC X(2) VALUE "XY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL P2103SQ USING W-G
               ON EXCEPTION DISPLAY "EXCEPTION"
           END-CALL
           DISPLAY "W-A=" W-A " W-B=" W-B
           STOP RUN.
       END PROGRAM P2103SM.
