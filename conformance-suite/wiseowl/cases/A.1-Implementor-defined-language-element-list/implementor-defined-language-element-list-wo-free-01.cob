*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2101_locate_named_file_beside_a_copy
*> rules: [DOC-A.1-14]
*> accept: [2002, 2014, 2023]
*> files: [pb2101_pay.cbl, pb2101_other.cbl]
*> portable: unverified
*> main: yes
*> build: ["pb2101_pay.cbl > P2101PAY", "pb2101_other.cbl > P2101PAY - Copy", "{self}"]
*>---
      *> ISO §2023:14.9.4.4 GR3b and Annex A.1 item 14 (docs/CONFORMANCE.md
      *> DOC-A.1-14, DESIGN-external-repository §7.4, kb/Work PB2101): the
      *> locator reads the file NAMED after the program first, and when that
      *> file carries the program nothing else is read.
      *>   cite.py --check 14.9.4.4 "If the program cannot be located or
      *>     identifier-1 references a zero-length item, the
      *>     EC-PROGRAM-NOT-FOUND exception condition is set to exist."
      *>     -> OK 3)
      *> P2101PAY.dll carries the program P2101PAY, and "P2101PAY - Copy.dll"
      *> (a copy a user made) carries a DIFFERENT build of the same name; a
      *> scan of the directory would find the program in both. The named
      *> file answers, so the program is located, and it is the named
      *> file's.
      IDENTIFICATION DIVISION.
      PROGRAM-ID. P2101C.
      PROCEDURE DIVISION.
      MAIN-PARA.
          CALL "P2101PAY"
              ON EXCEPTION DISPLAY "NOT LOCATED"
          END-CALL
          STOP RUN.
      END PROGRAM P2101C.
*>--- test
*> id: pb2101_locate_program_not_named_after_its_file
*> rules: [DOC-A.1-14]
*> accept: [2002, 2014, 2023]
*> files: [pb2101_callee_in_library.cbl]
*> portable: unverified
*> main: yes
*> build: ["pb2101_callee_in_library.cbl > P2101LIB", "{self}"]
*>---
      *> ISO §2023:14.9.4.4 GR3b and Annex A.1 item 14: a CALL's program is LOCATED
      *> when it is registered in the run unit, and HOW a separately compiled
      *> program reaches the run unit is the implementor's (docs/CONFORMANCE.md
      *> DOC-A.1-14, DESIGN-external-repository §7.4, §11.2, kb/Work PB2101).
      *>   cite.py --check 14.9.4.4 "If the program cannot be located or
      *>     identifier-1 references a zero-length item, the
      *>     EC-PROGRAM-NOT-FOUND exception condition is set to exist."
      *>     -> OK 3)
      *>   cite.py --check 14.6.1 "A run unit contains one or more runtime
      *>     modules" -> OK
      *> WiseOwl COBOL locates a sibling module by the program's name FIRST
      *> (the file named after it), then by the index every module carries
      *> in its repository record, so a program whose assembly is not named
      *> after it is found too. Here the callee P2101CALLEE is compiled into
      *> P2101LIB.dll, beside the caller: no file is named P2101CALLEE.dll,
      *> and the CALL still locates it (GR3 b is not raised) and runs it.
      IDENTIFICATION DIVISION.
      PROGRAM-ID. P2101A.
      PROCEDURE DIVISION.
      MAIN-PARA.
          DISPLAY "BEFORE"
          CALL "P2101CALLEE"
              ON EXCEPTION DISPLAY "NOT FOUND"
              NOT ON EXCEPTION DISPLAY "LOCATED"
          END-CALL
          DISPLAY "AFTER"
          STOP RUN.
      END PROGRAM P2101A.
*>--- test
*> id: pb2101_locate_two_assemblies_one_name
*> rules: [DOC-A.1-14]
*> accept: [2002, 2014, 2023]
*> files: [pb2101_dup_first.cbl, pb2101_dup_second.cbl]
*> portable: unverified
*> main: yes
*> build: ["pb2101_dup_first.cbl > P2101LIBX", "pb2101_dup_second.cbl > P2101LIBY", "{self}"]
*>---
      *> ISO §2023:8.3.2.2 2): one externalized name identifies ONE instance in a
      *> run unit, and §2023:14.9.4.4 GR3b: a program that "cannot be located"
      *> is EC-PROGRAM-NOT-FOUND (docs/CONFORMANCE.md DOC-A.1-14,
      *> DESIGN-external-repository §7.4, §11.3, kb/Work PB2101).
      *>   cite.py --check 8.3.2.2 "when two or more source elements identify
      *>     something with the same externalized name, they refer to the
      *>     same instance" -> OK 2)
      *>   cite.py --check 14.9.4.4 "If the program cannot be located or
      *>     identifier-1 references a zero-length item, the
      *>     EC-PROGRAM-NOT-FOUND exception condition is set to exist."
      *>     -> OK 3)
      *> Two DIFFERENT compiled modules, P2101LIBX.dll and P2101LIBY.dll,
      *> each define the program P2101DUP, and neither is named after it, so
      *> the locator finds both through their indexes: the name is
      *> ambiguous, no module is loaded, and the program is not located.
      *> (Two copies of ONE build are one entry, not a collision.)
      IDENTIFICATION DIVISION.
      PROGRAM-ID. P2101B.
      PROCEDURE DIVISION.
      MAIN-PARA.
          DISPLAY "BEFORE"
          CALL "P2101DUP"
              ON EXCEPTION DISPLAY "NOT LOCATED"
              NOT ON EXCEPTION DISPLAY "LOCATED"
          END-CALL
          DISPLAY "AFTER"
          STOP RUN.
      END PROGRAM P2101B.
*>--- test
*> id: w59h_listing_stage_inert
*> rules: [DOC-A.1-200]
*> accept: [2002]
*> files: [w59hcb.cpy]
*> portable: unverified
*>---
      *> kb/Work PB1536 Q1 / R43 item 3 - Annex A.1 item 200 (the STAGE of
      *> processing the LISTING and PAGE directives and the SUPPRESS phrase
      *> of COPY) is conditioned on the implementor producing listings, and
      *> WiseOwl COBOL never produces one (A.1 item 117): docs/CONFORMANCE.md
      *> section 7 records item 200 as "Condition absent.".
      *>   cite.py --check A.1 "Conditionally required: If the associated
      *>     feature or language element is implemented then this element
      *>     is also required." -> OK A.1
      *>   cite.py --check 7.3.18.3 "If the compiler does not produce a
      *>     source listing, the LISTING directive shall be ignored"
      *>     -> OK 7.3.18.3 1)
      *>   cite.py --check 7.3.19.4 "If a source listing is not being
      *>     produced, a PAGE directive shall have no effect."
      *>     -> OK 7.3.19.4 3)
      *>   cite.py --check 7.2.3.4 "If the SUPPRESS phrase is specified,
      *>     library text incorporated as a result of COPY statement
      *>     processing is not listed." -> OK 7.2.3.4 4)
      *> THIS PROGRAM IS THE WITNESS that none of the three reaches the
      *> program: each is written at a point where it would change a
      *> listing, and the run is exactly the run without them.
      *> DERIVATION of every .out line:
      *>   V=ABC   the copybook's 01 W-V VALUE "ABC" is incorporated in
      *>           full; SUPPRESS PRINTING governs only its LISTING.
      *>   N=2     the procedure between >>LISTING OFF and >>LISTING ON
      *>           and after >>PAGE is compiled: ADD 1 runs twice.
      *> 2002 dir: >>LISTING and >>PAGE (7.3) are COBOL-2002 directives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W59HLIST.
       >>LISTING OFF
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY w59hcb SUPPRESS PRINTING.
       01 N PIC 9 VALUE 0.
       >>PAGE STAGE OF PROCESSING
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO N
       >>LISTING ON
           ADD 1 TO N
           DISPLAY "V=" W-V
           DISPLAY "N=" N
           GOBACK.
END PROGRAM W59HLIST.
*>--- test
*> id: pb1531-ec-imp-suffix-raise
*> rules: [DOC-A.1-99]
*> portable: unverified
*>---
      *> kb/Work PB1531 - an EC-IMP-suffix names no exception condition.
      *> §2023:14.6.13.1.1: "The first type of level-3 exception-names for
      *> implementor-defined exceptions are defined by the implementor by
      *> creating a level-3 exception-name starting with the characters
      *> 'EC-IMP-'" and "The implementor defines the action to be taken,
      *> the fatality, and when any of these exceptions are raised."
      *>   OK  §2023:14.6.13.1.1  (General)
      *> This implementation defines none (docs/CONFORMANCE.md
      *> DOC-A.1-99), so RAISE EXCEPTION EC-IMP-WIBBLE names nothing
      *> §2023:14.6.13.1 lists: §2023:14.9.29.3 SR1 "Exception-name-1 shall be a
      *> level-3 exception-name" is unsatisfiable, and the program is
      *> refused with COBOL0711. (It used to compile and terminate
      *> the run unit with 'EC-IMP-WIBBLE (fatal)'.) The complement -
      *> the level-2 name EC-IMP stays valid - is golden
      *> 2002/l1_dns_a1_99_ec_imp_level2_valid.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1531N1.
       PROCEDURE DIVISION.
       MAIN.
           RAISE EXCEPTION EC-IMP-WIBBLE
           STOP RUN.
